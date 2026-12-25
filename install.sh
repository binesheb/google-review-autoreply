#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

PRODUCT="Review Intelligence Platform"
DEFAULT_INSTALL_DIR="/opt/review-intelligence"
DEFAULT_PORT="8000"
DEFAULT_TIMEZONE="UTC"
DEFAULT_MODEL="qwen3:4b"
# Pin upgrades by setting REVIEW_PLATFORM_REF to a reviewed branch name or exact commit SHA.
REVIEW_PLATFORM_REF="${REVIEW_PLATFORM_REF:-main}"

log() { printf '\n[Review Intelligence] %s\n' "$*"; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

[[ "$(id -u)" -eq 0 ]] || die "Run as root: curl -fsSL https://raw.githubusercontent.com/binesheb/google-review-autoreply/main/install.sh | sudo bash"
command -v curl >/dev/null 2>&1 || die "curl is required."


. /etc/os-release

install_docker_debian() {
  log "Installing Docker Engine and Compose from Docker's official repository..."
  apt-get update
  apt-get install -y ca-certificates curl gnupg python3 git
  install -m 0755 -d /etc/apt/keyrings

  if [[ "$ID" == "ubuntu" ]]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    cat >/etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  elif [[ "$ID" == "debian" ]]; then
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    cat >/etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $VERSION_CODENAME
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  else
    return 1
  fi

  apt-get update
  apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  systemctl enable --now docker
}

if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  case "$ID" in
    ubuntu|debian) install_docker_debian || die "Docker installation failed." ;;
    *) die "This installer currently supports Ubuntu and Debian. Install Docker Engine + Compose for another distribution, then rerun." ;;
  esac
fi

# Use a Git checkout for new installations, so the documented updater actually
# works. Never reinstall over an existing directory or change its configuration.
if ! command -v git >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
  case "$ID" in
    ubuntu|debian) apt-get update && apt-get install -y git python3 ;;
    *) die "Git and Python 3 are required." ;;
  esac
fi
INSTALL_DIR="${INSTALL_DIR:-$DEFAULT_INSTALL_DIR}"
APP_NAME="${APP_NAME:-$PRODUCT}"
APP_PORT="${APP_PORT:-$DEFAULT_PORT}"
APP_TIMEZONE="${APP_TIMEZONE:-$DEFAULT_TIMEZONE}"
AI_MODEL="${AI_MODEL:-$DEFAULT_MODEL}"
ADMIN_USERNAME="${ADMIN_USERNAME:-admin}"
AUTO_PUBLISH_ENABLED="${AUTO_PUBLISH_ENABLED:-false}"

if [[ "${NONINTERACTIVE:-0}" != "1" ]]; then
  # curl | sudo bash uses stdin for the script, not operator input.
  exec 3</dev/tty || die "No interactive terminal; use NONINTERACTIVE=1."
  read -r -p "Installation directory [$INSTALL_DIR]: " v <&3; INSTALL_DIR="${v:-$INSTALL_DIR}"
  read -r -p "Product name [$APP_NAME]: " v <&3; APP_NAME="${v:-$APP_NAME}"
  read -r -p "Admin username [$ADMIN_USERNAME]: " v <&3; ADMIN_USERNAME="${v:-$ADMIN_USERNAME}"
  if [[ -z "${ADMIN_PASSWORD_HASH:-}" ]]; then
    while true; do
      read -r -s -p "Admin password: " p1 <&3; echo
      read -r -s -p "Confirm admin password: " p2 <&3; echo
      [[ "$p1" == "$p2" && -n "$p1" ]] && break
      echo "Passwords do not match. Try again."
    done
    ADMIN_PASSWORD="$p1"
  fi
  read -r -p "Web port [$APP_PORT]: " v <&3; APP_PORT="${v:-$APP_PORT}"
  read -r -p "Timezone [$APP_TIMEZONE]: " v <&3; APP_TIMEZONE="${v:-$APP_TIMEZONE}"
  read -r -p "Local AI model [$AI_MODEL]: " v <&3; AI_MODEL="${v:-$AI_MODEL}"
  read -r -p "Enable automatic publishing now? [y/N]: " v <&3
  [[ "${v:-N}" =~ ^[Yy]$ ]] && AUTO_PUBLISH_ENABLED=true || AUTO_PUBLISH_ENABLED=false
  exec 3<&-
fi
[[ "$INSTALL_DIR" = /* && "$INSTALL_DIR" != / && ! -L "$INSTALL_DIR" ]] || die "Choose an absolute, non-symlink installation directory."
if [[ -e "$INSTALL_DIR" ]]; then
  [[ -d "$INSTALL_DIR" && -z "$(find "$INSTALL_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ]] ||
    die "Existing nonempty installation or directory detected. Use scripts/update.sh for a Git installation; archive installations require an explicitly backed-up migration. Nothing was overwritten."
fi
[[ "$APP_PORT" =~ ^[0-9]{1,5}$ ]] && (( 10#$APP_PORT >= 1 && 10#$APP_PORT <= 65535 )) || die "Invalid TCP port."

# Generate secrets only when they do not already exist.
if [[ -z "${SECRET_KEY:-}" ]]; then
  SECRET_KEY="$(python3 - <<'PY'
import secrets
print(secrets.token_urlsafe(48))
PY
)"
fi
if [[ -z "${POSTGRES_PASSWORD:-}" ]]; then
  POSTGRES_PASSWORD="$(python3 - <<'PY'
import secrets
print(secrets.token_urlsafe(32))
PY
)"
fi
if [[ -z "${ADMIN_PASSWORD_HASH:-}" ]]; then
  [[ -n "${ADMIN_PASSWORD:-}" ]] || die "An admin password is required on first install."
  export ADMIN_PASSWORD
  ADMIN_PASSWORD_HASH="$(python3 - <<'PY'
import hashlib, os
password=os.environ['ADMIN_PASSWORD'].encode()
salt=os.urandom(16).hex()
digest=hashlib.pbkdf2_hmac('sha256', password, salt.encode(), 210000).hex()
print(f'pbkdf2_sha256$210000${salt}${digest}')
PY
)"
  unset ADMIN_PASSWORD
fi

log "Installing application files into $INSTALL_DIR"
# Clone only into an empty path; Git rejects a destination populated concurrently.
mkdir -p "$(dirname -- "$INSTALL_DIR")"
if [[ "$REVIEW_PLATFORM_REF" =~ ^[0-9a-fA-F]{40}$ ]]; then
  git clone --no-checkout https://github.com/binesheb/google-review-autoreply.git "$INSTALL_DIR"
  git -C "$INSTALL_DIR" fetch origin "$REVIEW_PLATFORM_REF"
  git -C "$INSTALL_DIR" checkout --detach "$REVIEW_PLATFORM_REF"
  [[ "$(git -C "$INSTALL_DIR" rev-parse HEAD)" == "${REVIEW_PLATFORM_REF,,}" ]] || die "Pinned revision mismatch."
else
  git check-ref-format --branch "$REVIEW_PLATFORM_REF" >/dev/null || die "Invalid branch name."
  git clone --branch "$REVIEW_PLATFORM_REF" https://github.com/binesheb/google-review-autoreply.git "$INSTALL_DIR"
fi
for required_path in docker-compose.yml Dockerfile pyproject.toml app alembic; do
  [[ -e "$INSTALL_DIR/$required_path" ]] || die "Incomplete checkout: $required_path"
done

cat >"$INSTALL_DIR/.env" <<EOF
APP_NAME=$(printf '%s' "$APP_NAME" | sed 's/[&|]/_/g')
APP_ENV=production
APP_PORT=$APP_PORT
APP_TIMEZONE=$APP_TIMEZONE
ADMIN_USERNAME=$ADMIN_USERNAME
ADMIN_PASSWORD_HASH='$ADMIN_PASSWORD_HASH'
SECRET_KEY=$SECRET_KEY
POSTGRES_HOST=postgres
POSTGRES_PORT=5432
POSTGRES_DB=review_platform
POSTGRES_USER=review_platform
POSTGRES_PASSWORD=$POSTGRES_PASSWORD
QDRANT_URL=http://qdrant:6333
AI_BASE_URL=http://ollama:11434
AI_MODEL=$AI_MODEL
GOOGLE_ENABLED=false
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
GOOGLE_REDIRECT_URI=http://localhost:$APP_PORT/api/google/oauth/callback
GOOGLE_ACCESS_TOKEN=
GOOGLE_ACCOUNT_ID=
AUTO_PUBLISH_ENABLED=$AUTO_PUBLISH_ENABLED
AUTOMATION_PAUSED=true
POLL_INTERVAL_MINUTES=10
DAILY_PUBLISH_LIMIT=25
LOG_LEVEL=INFO
EOF
chmod 600 "$INSTALL_DIR/.env"

cd "$INSTALL_DIR"
log "Building and starting the platform..."
docker compose up -d --build --remove-orphans --wait --wait-timeout 300

log "Waiting for the application..."
for _ in $(seq 1 90); do
  if curl -fsS "http://127.0.0.1:${APP_PORT}/api/health" >/dev/null 2>&1; then break; fi
  sleep 2
done
curl -fsS "http://127.0.0.1:${APP_PORT}/api/health" >/dev/null 2>&1 || { docker compose ps; docker compose logs --tail=100 api || true; die "The application did not become healthy."; }

cat >/usr/local/bin/review-platform <<EOF
#!/usr/bin/env bash
set -e
cd $(printf '%q' "$INSTALL_DIR")
exec docker compose "\$@"
EOF
chmod +x /usr/local/bin/review-platform

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
log "Installation complete."
echo "Dashboard: http://${IP:-localhost}:${APP_PORT}/"
echo "API docs:  http://${IP:-localhost}:${APP_PORT}/docs"
echo "Health:    http://${IP:-localhost}:${APP_PORT}/api/health"
echo "Install:   $INSTALL_DIR"
echo "Commands:  review-platform ps | logs | up -d | down"
echo "Publishing: $AUTO_PUBLISH_ENABLED (automation remains PAUSED until enabled in the product)"
