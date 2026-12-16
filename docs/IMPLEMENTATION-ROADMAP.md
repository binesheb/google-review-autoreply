# google-review-autoreply — Implementation Roadmap

**Canonical roadmap** · Baseline date: 2026-12-14 · State: **IN PROGRESS — security findings identified**

Repository: `binesheb/google-review-autoreply`. Confirm project purpose, users, supported platforms, data sensitivity, integrations, constraints and lifecycle from committed evidence; do not invent scope or mark untested work complete.

## Industry engineering baseline

Apply the relevant controls, not every control indiscriminately:
- [NIST SSDF SP 800-218 v1.1](https://csrc.nist.gov/pubs/sp/800/218/final) — secure SDLC: prepare, protect, produce, respond.
- [OWASP ASVS 5.0.0](https://asvs.owasp.org/), [OWASP Top 10](https://owasp.org/www-project-top-ten/) and [Cheat Sheets](https://cheatsheetseries.owasp.org/) — web/API security; select a risk-based verification level.
- [CWE](https://cwe.mitre.org/) — weakness taxonomy.
- [SLSA v1.2](https://slsa.dev/spec/v1.2/) and [OpenSSF Scorecard](https://scorecard.dev/) — source/build/release supply-chain controls.
- Relevant [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks) and vendor/platform hardening guidance.
- Adapt for mobile, desktop, embedded, infrastructure, data and docs-only projects. No certification or compliance claim is implied.

## Requirements and design

- [ ] Locate authoritative PRD/product brief or record PRD NOT PRESENT and decision whether needed.
- [ ] Trace each requirement to code/config, test and acceptance evidence; reconcile stale/conflicting docs.
- [ ] Document system context, interfaces, data classification, trust boundaries, threat model and failure modes.
- [ ] Maintain architecture and ADRs; cross-link existing plans and keep this file as the canonical implementation roadmap.

## Delivery phases

| Phase | Deliverable / gate | Status |
|---|---|---|
| P0 Discovery | Inventory requirements, code, tests, dependencies, workflows, deployment and docs | NOT ASSESSED |
| P1 Design | Architecture, threat model, data flows, ADRs, acceptance criteria | NOT ASSESSED |
| P2 Foundation | Reproducible build, configuration/secrets handling, CI and test harness | NOT ASSESSED |
| P3 Implementation | Traceable features and fixes; acceptance tests pass | NOT ASSESSED |
| P4 Assurance | Security, SCA, static, integration, performance and recovery tests as applicable | NOT ASSESSED |
| P5 Release | Version, release notes, SBOM, provenance/signing where feasible, deploy/rollback | NOT ASSESSED |
| P6 Operations | Monitoring, alerting, backups, restore, support and vulnerability response | NOT ASSESSED |

## Security, privacy and resilience

- [ ] Threat model assets, entry points, trust boundaries and abuse scenarios.
- [ ] Review authentication, authorization, least privilege and tenant/site isolation where applicable.
- [ ] Validate input/output, injection, file handling, rate limiting and abuse controls.
- [ ] Scan secrets and protect credentials in code, logs, images, CI and artifacts; define rotation and incident response.
- [ ] Review encryption, keys/certificates, data minimization, retention, deletion and audit trails.
- [ ] Review dependencies, provenance, licenses, patch policy, CI permissions, protected branches and workflow pinning.
- [ ] Review host/container/network exposure, service accounts, permissions and backup/recovery as relevant.
- [ ] For mobile/device/firmware: assess device identity, transport security, update signing, anti-rollback and local data protection as relevant.
- [ ] Record each issue with stable ID, severity, confidence, file/line evidence, impact, standard mapping, remediation, testable verification and residual risk.

## Verification and release gates

- [ ] Unit, integration, end-to-end and negative/authorization tests.
- [ ] Static analysis, lint/type checks, dependency/SCA, license and secret scans.
- [ ] IaC/container/device/configuration scans where applicable.
- [ ] SBOM and artifact integrity/provenance; signing where supported.
- [ ] Compatibility, performance, accessibility and resilience checks as applicable.
- [ ] Migration, backup/restore, rollback and DR rehearsal for stateful services.
- [ ] CI evidence and documented release approval; unresolved blocking findings prevent production release.

## Operational and documentation deliverables

Document install/configuration, prerequisites, ports/network flows, secret provisioning, data persistence, migrations, health checks, logs/metrics/alerts, backups, restore, upgrade, rollback, support and end-of-life. Maintain one authoritative PRD, architecture/ADR, SECURITY, test, install, operations/recovery and troubleshooting guide where needed. Cross-link and avoid conflicting copies.

## Task register

Statuses: **NOT ASSESSED, OPEN, PLANNED, IN PROGRESS, BLOCKED, FIXED—UNVERIFIED, VERIFIED, ACCEPTED RISK**. VERIFIED requires implemented fix plus test/evidence, reviewer and date. Accepted risk requires rationale, approver and review date.

| ID | Work item | Priority | Status | Acceptance evidence |
|---|---|---|---|---|
| ENG-001 | Repository, PRD and requirements baseline | High | NOT ASSESSED | Inventory and traceability |
| SEC-001 | Threat model and applicable security review | High | NOT ASSESSED | Threat model and mapped test results |
| QA-001 | Automated quality/security gates | High | NOT ASSESSED | Passing CI evidence |
| OPS-001 | Deployment, rollback and recovery validation | High | NOT ASSESSED | Rehearsal or justified N/A |

For every finding add severity, confidence, path/line, evidence, impact, control mapping, remediation, verification, dependency, owner only if known and residual risk.

## Change control

Safe documentation-only changes are allowed. Production, credentials, personal data, network exposure, firmware, destructive migrations and persistent storage require explicit approval, backup, change plan and rollback. Never claim fixes without implementation and verification. Reassess each audit cycle; preserve history.

## Review log

| Date | Result |
|---|---|
| 2026-12-14 | Standard roadmap baseline created; project-specific state remains NOT ASSESSED pending evidence-based review |


## Evidence-based security finding — 2026-12-14

| ID | Severity | Finding | Evidence | Status | Tracking |
|---|---|---|---|---|---|
| REVIEW-SEC-001 | P1 | Login abuse throttling, server-side session revocation, and minimal public health output | `app/api/auth.py` has no visible login rate limiter; `app/security.py` uses stateless 8-hour signed sessions without server-side revocation; `app/api/health.py` publicly returns integration flags, model and environment details. | OPEN — no fix claimed | https://github.com/binesheb/google-review-autoreply/issues/10 |

### Release gate

Before enabling unattended publishing or connecting production review sources, implement and verify the linked controls with login abuse, session revocation, logout, and health-disclosure tests. Preserve the deterministic safety gate and default-paused automation.


## Additional evidence-based security finding — 2026-12-14

| ID | Severity | Finding | Evidence | Status | Tracking |
|---|---|---|---|---|---|
| REVIEW-SEC-002 | P1 | API exposure and privileged installer source integrity | `docker-compose.yml` publishes API port 8000 on all host interfaces by default; `install.sh` defaults privileged installation to mutable `main`, although an immutable SHA override exists. | OPEN — no fix claimed | https://github.com/binesheb/google-review-autoreply/issues/11 |

### Additional release gate

The API must be reachable only through the approved private/reverse-proxy path, and privileged installation must use an immutable, integrity-verified release reference. Validate the actual production firewall and proxy configuration before closure.


## Source-level security findings — 2026-12-14

### GRA-SEC-001 — Medium — login endpoint has no application rate limiting
- **Status:** OPEN
- **Confidence:** High
- **Evidence:** `app/api/auth.py` login handler (around line 27) verifies credentials and returns 401 on failure; no throttling, lockout, progressive delay or abuse-control dependency is applied in this handler. `tests/test_security.py` covers password/session round trips but no brute-force throttling.
- **Impact / assets:** Admin account is exposed to password-guessing and credential-stuffing attempts if the API is reachable.
- **Mapping:** CWE-307; OWASP ASVS 5.0 V2 Authentication.
- **Remediation:** Add shared, distributed rate limiting keyed by account and source with safe proxy/IP handling, progressive backoff and monitoring; do not permanently lock accounts in a denial-of-service-prone way.
- **Verification:** automated repeated-failure tests enforce thresholds across workers/restarts; legitimate recovery remains possible; events are audited without logging passwords.

### GRA-SEC-002 — Medium — signed admin sessions are not individually revocable server-side
- **Status:** OPEN
- **Confidence:** High
- **Evidence:** `app/security.py` creates a signed session containing only the username (around line 35); `read_session` validates signature and an eight-hour maximum age. `app/api/auth.py` logout deletes the browser cookie but does not revoke the token server-side.
- **Impact / assets:** A copied/stolen session token remains usable until expiry or signing-key rotation, even after the user logs out.
- **Mapping:** CWE-613; OWASP ASVS 5.0 V3 Session Management.
- **Remediation:** Add a server-side session identifier/version or revocation registry, rotate session identifiers on authentication, invalidate on logout/password change/privilege changes, and provide an administrative revoke-all control.
- **Verification:** copied token fails immediately after logout/revocation; concurrent session tests and expiry tests pass; session IDs are not exposed in logs or UI.

### GRA-SEC-003 — Medium — password hashing work factor needs policy review
- **Status:** OPEN
- **Confidence:** High
- **Evidence:** `app/security.py` uses PBKDF2-HMAC-SHA256 with 210,000 iterations (around line 14). The repository does not document a risk-based rationale or migration policy for this work factor.
- **Impact / assets:** If the admin password database is disclosed, lower offline guessing cost increases risk compared with current password-hashing guidance.
- **Mapping:** CWE-916; OWASP Password Storage Cheat Sheet.
- **Remediation:** Re-evaluate against current OWASP guidance and target hardware; use a reviewed adaptive password hash or an approved PBKDF2 work factor; version hashes and rehash on successful login.
- **Verification:** benchmark on deployment hardware; tests verify legacy hash migration and constant-time comparison; no plaintext credentials are stored.

## Review scope update
Inspected `app/security.py`, auth/admin/settings/review/case routers, configuration, Compose and CI. Protected routers inspected use `require_admin`; this is positive evidence, not proof that every route is protected. No application tests were executed and no live deployment was tested.

## Source reassessment — 2026-12-16

### GRA-SEC-004 — High — approval is not bound to the exact draft being published
- **Status:** OPEN
- **Confidence:** High
- **Evidence:** `app/api/reviews.py`, `approve()` records an `Approval` with both `review_id` and the current `latest.id` as `draft_id`. In `publish()`, the approval lookup filters only by `review_id` and `action == "approve"`; it does not require `Approval.draft_id == latest.id`. The subsequent publisher sends `latest.response_text`.
- **Impact / assets:** An approval for an earlier draft of a review can satisfy the publish gate for a newer draft. This can cause an edited or regenerated response that was never approved to be published to Google Business Profile. Affected assets include customer-facing public replies, review workflow integrity and the approval audit trail.
- **Mapping:** CWE-862 (Missing Authorization), CWE-863 (Incorrect Authorization), OWASP ASVS 5.0.0 V8 (Data Protection) and V14 (Configuration) only where relevant; primary control is transaction/action-level authorization and approval integrity.
- **Remediation:** Require the approval record to reference the exact current draft ID and an immutable digest of the response text; reject if the draft changed after approval. Make approval single-use or explicitly define repeat-publication semantics. Record the approved draft ID/digest in the publish audit event. Consider a transactional state transition to prevent races between approval and publication.
- **Verification:** Integration test: approve draft A, create draft B for the same review, then attempt publish; it must return 403/409 and make no Google API call. Approve draft B and verify only B's exact response digest is sent. Add a concurrent edit/publish test and verify the audit record identifies the published draft/digest.
- **Residual risk:** Until fixed, stale approval can authorize publication of changed customer-facing content. No live Google publication was attempted.

### Reassessment notes
- **Positive control:** inspected protected review, admin, case, settings and Google routers use `require_admin` dependencies. This is source evidence for the inspected routes, not proof of complete runtime protection.
- **Existing finding GRA-SEC-001:** login handler still has no visible rate limiter in `app/api/auth.py`; OPEN.
- **Existing finding GRA-SEC-002:** signed eight-hour session has no server-side per-session revocation; logout deletes the cookie only; OPEN.
- **Existing finding GRA-SEC-003:** PBKDF2-HMAC-SHA256 uses 210,000 iterations; keep OPEN pending documented policy/benchmark and migration decision, not a claim that the hash is broken.
- **Deployment:** Compose publishes the API as `${APP_PORT:-8000}:8000` without explicit loopback binding. Actual exposure depends on host firewall/reverse proxy and remains NOT ASSESSED.
- **Verification boundary:** no tests, build, SCA, secret scan, live Google API call, production deployment or database restore was run in this cycle. No finding is VERIFIED.


## Security remediation — 2026-12-16

### GRA-SEC-004 — Draft-bound approval integrity
- **Implementation status:** VERIFIED — GitHub Actions CI run `49758444118` passed on commit `43e18b0965399783b42d288d8b1a57f361cae21e` (2026-12-16).
- Added `approvals.response_digest` (nullable for legacy records; legacy approvals fail closed).
- Approval now records the exact draft ID and SHA-256 digest of the approved response.
- Publishing now requires an approval for the current latest draft and an exact digest match. Approval of an earlier draft cannot authorize a later draft.
- Publication audit detail records the published draft ID, response digest and authorization mode.
- Added regression tests for stale approval, post-approval content tampering and successful exact-draft publication.
- Added Alembic migration `0002_approval_response_digest`; downgrade removes only the new column.
- **Verification evidence:** 14 tests passed; Ruff formatting and lint passed; Python module validation, shell-script validation, Compose validation and production Docker image build all passed in CI. Regression tests prove stale-draft approval and post-approval text tampering are rejected without calling Google; exact approved content publishes successfully against a mocked Google client.
- **Residual risk:** Concurrent mutation/publish serialization and live PostgreSQL migration execution still require dedicated integration verification. No live Google publication was performed.


### Verification boundary

The CI result verifies the code path and SQLite-backed regression suite only. A live PostgreSQL migration/rollback rehearsal, concurrent publish/edit test, and live Google Business Profile integration test remain outstanding. This fix does not close the separate authentication/session, health-disclosure, or deployment-exposure findings.
