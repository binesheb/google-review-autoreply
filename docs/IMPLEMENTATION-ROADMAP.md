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


## Fresh source recheck — 2026-12-18

### GRA-SEC-004 — High — stale approval can authorize a different response draft

- **Status:** OPEN — directly re-confirmed; no application fix or test execution in this audit.
- **Confidence:** High.
- **Current evidence:**
  - `app/api/reviews.py` blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`: `approve()` associates the approval with the current latest draft ID. `publish()` obtains the latest draft, then queries an approval using only review ID and action; the query does not constrain `Approval.draft_id` to the latest draft ID. It then sends the latest draft's response text to Google Business Profile.
  - `app/review/workflow.py` blob `a59eed64697b0e0d2bb443fcef3243ca723818bd`: the workflow-level approval also stores a draft ID, while publication authorization must be checked against the exact draft being published.
  - `tests/test_review_workflow.py` blob `8a01d7054f5d8d8cec94bd9740411c4715ca30c3`: current tests cover edit invalidating safety and basic approval, but the retrieved file does not contain the required approve-draft-A / create-draft-B / publish-B negative regression test.
- **Impact:** An approval for an older response can potentially authorize publication of a later changed response for the same review. This affects public customer-facing replies and approval/audit integrity.
- **Mapping:** CWE-862, CWE-863; NIST SSDF PW.8; transaction/action-level authorization integrity. ASVS 5.0.0 mapping should be selected at the requirement level for authorization and data integrity rather than claiming a whole chapter is satisfied.
- **Remediation:** Bind approval to both the exact draft ID and immutable response digest; re-check both inside the publish transaction immediately before external publication; define single-use approval semantics; persist the published draft ID/digest in the audit event; handle concurrent edit/publish races.
- **Verification:** Approve draft A, create draft B, attempt publish and assert 403/409 with no Google API call; approve B and assert only B's exact digest is sent; add concurrent edit/publish test; verify audit row records the published draft ID and digest.
- **Residual risk:** OPEN until code is changed and integration tests demonstrate that stale approval cannot authorize a changed response. No Google publication was attempted.


## GRA-SEC-004 — Approval must be bound to the exact draft — evidence recheck 2026-12-18

- **Status:** OPEN.
- **Confidence:** High for the current source path; runtime publication was not invoked.
- **Evidence:** `app/api/reviews.py` (blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`) approves the latest draft and stores its `draft_id` in an `Approval` record. Its publish handler then queries the latest approval using only `review_id` and `action == "approve"`, without requiring `approved.draft_id == latest.id`, before publishing `latest.response_text`. `app/review/workflow.py` (blob `a59eed64697b0e0d2bb443fcef3243ca723818bd`) likewise records draft IDs for approval. `tests/test_review_workflow.py` (blob `8a01d7054f5d8d8cec94bd9740411c4715ca30c3`) contains workflow safety tests but no test proving approval of draft A cannot authorize changed draft B.
- **Impact:** A prior approval can remain usable after a newer draft is generated, potentially publishing unreviewed response content.
- **Remediation:** Bind publication authorization to the exact current draft ID and preferably a canonical content digest; invalidate approval when the response changes or is regenerated; perform the authorization check atomically with publication state transitions.
- **Verification:** Approve A, generate B, attempt publish, assert rejection and zero Google API calls; approve B, assert only B's exact digest is publishable; test concurrent draft/approval changes and auto-publish policy separately.
- **Residual risk:** No live Google Business Profile call, concurrency test or production deployment was exercised in this review.

## Evidence refresh — 2026-12-18 13:24 IST

- **GRA-SEC-004 remains OPEN — High.** Fresh default-branch retrieval of `app/api/reviews.py`, blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`. Approval handler begins at line 165; publication handler begins at line 201; publication selects the latest draft at line 172; the approval query begins at line 216; and filters by review ID/action at line 217 without requiring `approved.draft_id` to equal the selected draft ID.
- **Impact:** approval of an earlier draft may remain eligible after a newer response is created, permitting publication of content that was not the exact content approved.
- **Required remediation:** bind approval to immutable draft ID and preferably a canonical response-content digest; publication must compare both against the exact payload about to be sent. Invalidate approvals whenever draft content changes and enforce checks transactionally.
- **Verification:** approve draft A, create/edit draft B, attempt publication and assert rejection before any Google API call; approve B and assert only B's exact content/digest is published; test concurrent draft/approval changes and audit the approved ID/digest.
- **Residual risk:** no code change, test run, Google API call or live publication was performed. No finding is VERIFIED.


## Fresh source reassessment — 2026-12-18

### GRA-SEC-004 — High — publication approval is not bound to the exact draft

- **Status:** OPEN.
- **Confidence:** High for the inspected code path.
- **Current source:** `app/api/reviews.py`, blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`.
- **Evidence:** `app/api/reviews.py:165` `def approve(`; `app/api/reviews.py:178` `Approval(`; `app/api/reviews.py:180` `draft_id=latest.id,`; `app/api/reviews.py:201` `def publish(`; `app/api/reviews.py:216` `select(Approval)`; `app/api/reviews.py:217` `.where(Approval.review_id == review.id, Approval.action == "approve")`; `app/api/reviews.py:225` `review.source_name, latest.response_text`; `app/api/reviews.py:229` `db.add(OwnerReply(review_id=review.id, response_text=latest.response_text, actor=actor))`. Approval stores the latest draft ID, but publication selects an approval by review ID/action and publishes the latest draft response. The publication lookup does not constrain the approval to the draft ID being published.
- **Test review:** `tests/test_review_workflow.py`, blob `8a01d7054f5d8d8cec94bd9740411c4715ca30c3`; no draft-A-approved/draft-B-published rejection test was found in the inspected test file.
- **Impact:** An approval for an earlier response may authorize a later, changed response for the same review.
- **Remediation:** Bind publication authorization to the exact draft ID and immutable response content (for example, a stored content digest); fail closed when the approved draft does not match. Keep auto-publish as a separately explicit policy path.
- **Verification:** Approve A, create B, attempt to publish B and assert rejection before any Google API call; approve B and assert only B's exact content can be published. Include concurrent draft/approval mutation tests. Record passing test evidence, reviewer and date before changing status.
- **Residual risk:** Live Google API behavior and concurrent production requests were not tested.


## Governance addendum — milestones, operations and observability

This addendum supplements the existing canonical roadmap. It does not claim implementation or verification of any control.

### Phased milestones and ownership

| Phase | Deliverable | Owner | Status | Dependencies | Acceptance evidence |
|---|---|---|---|---|---|
| 1. Requirements and design | Confirm lifecycle, PRD traceability, architecture, threat model and ADRs | NOT ASSIGNED | NOT ASSESSED | Product context | Reviewed requirement-to-component/test mapping and ADR record |
| 2. Implementation | Deliver prioritized features and remediation tasks with unit/integration/regression tests | NOT ASSIGNED | NOT ASSESSED | Phase 1 | Reproducible build and passing automated tests |
| 3. Security and quality | Complete SAST, SCA, secret, license, privacy and supply-chain reviews appropriate to project type | NOT ASSIGNED | NOT ASSESSED | Phase 2 | Scan evidence; critical/high findings dispositioned before release |
| 4. Release and operations | Validate deployment, rollback, monitoring, incident response and recovery | NOT ASSIGNED | NOT ASSESSED | Phase 3 | Release evidence, rollback rehearsal and restore evidence where stateful |

### Operations and observability

Define health checks, structured logs, metrics, error/latency or device-health signals, alert thresholds, audit events, escalation paths, retention limits and runbook links. Web services should monitor request/error/latency and authorization-denial rates; device/software-update projects should monitor update verification, activation, rollback and recovery; data-processing projects should monitor job freshness, failures and data-quality outcomes. Do not log credentials, tokens, personal data or raw customer/employee payloads unless explicitly necessary and protected. Current implementation and runtime evidence: NOT ASSESSED.

### Security and release gates

Use NIST SSDF SP 800-218 v1.1 as the SDLC baseline. For web/API components, select and document a proportionate OWASP ASVS 5.0.0 verification level and map applicable versioned requirements; classify weaknesses with CWE and use OWASP Top 10/Cheat Sheets. For other project types, use relevant CIS and platform/vendor hardening guidance. Review least-privilege CI, protected reviews, reproducible builds, unit/integration tests, SAST, SCA, secret scanning, license review, IaC/container scanning where applicable, SBOM, signed/provenanced artifacts where feasible, deployment/rollback and backup-restore evidence for stateful systems. Apply SLSA v1.2 and OpenSSF Scorecard practices proportionately. A checklist is not certification. Status remains NOT ASSESSED until test output, evidence reference, reviewer and date are recorded.


## Fresh approval-integrity source recheck — 2026-12-18 19:24 IST

- **GRA-SEC-004 — High — OPEN; confidence: High.** Current `app/api/reviews.py` (blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`) approves the latest draft by recording `draft_id=latest.id`. The publication handler selects the latest draft and retrieves the latest approval by review ID and action, but does not require `approved.draft_id == latest.id` before publishing `latest.response_text`.
- The current `tests/test_review_workflow.py` (blob `8a01d7054f5d8d8cec94bd9740411c4715ca30c3`) tests editing, approval recording and safety rejection, but does not establish the negative approval-A/create-B/publish-B case.
- **Impact/assets:** Google Business Profile owner-reply publication, review approval integrity and audit trail. A prior approval can potentially authorize a later changed draft for the same review; this source-level condition has not been exercised in a live Google integration.
- **Remediation:** bind publication authorization to the exact draft ID (and preferably immutable content/version digest); define how auto-publish eligibility interacts with manual approval; make approval invalidation explicit on draft edits/regeneration; preserve an auditable actor and decision.
- **Verification:** approve draft A, create draft B, attempt publish B and assert rejection before the Google client is called; approve B and assert only B's exact content is published; add regression coverage for concurrent/regenerated drafts and auto-publish policy.
- **Residual risk:** no code was changed and no tests or Google API calls were run. Finding remains OPEN.

## Audit evidence refresh — 2026-12-19

- Current default-branch `app/api/reviews.py` blob: `fcf2afe30ff0333acac4a548ac6fd8603d44990a`.
- The approval handler stores the latest draft ID in an Approval record. The publication handler queries the latest approval by review ID and action, but does not compare `approved.draft_id` with `latest.id` before calling the Google Business Profile API.
- Required regression remains: approve draft A, create draft B, verify publishing B is rejected before any Google API request; then approve B and publish B only.
- Static inspection only; no tests or Google API calls were executed. Keep the finding OPEN.


## Security evidence recheck — 2026-12-19

- **GRA-SEC-004 remains OPEN.** Fresh retrieval of `app/api/reviews.py` returned blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`. The approve handler binds an Approval to `latest.id`, but publish selects the latest approval by review ID/action and does not require `approved.draft_id == latest.id` before calling Google.
- **Impact:** approval of an earlier draft may authorize publication of a later, unreviewed draft for the same review.
- **Required remediation:** bind the approval to the exact draft/version and reject stale approvals before any external API call; define explicit auto-publish policy separately and audit the exact draft identifier/content hash.
- **Verification:** approve A, create B, attempt publish B; assert 403/409 and zero Google client calls. Then approve B and prove only B is sent. Add concurrency/stale-approval tests. Keep OPEN until automated tests pass and reviewer/date/commit are recorded.

## Evidence refresh — 2026-12-19 07:24 IST

- **Status:** Existing finding remains OPEN; this is source-evidence refresh, not remediation or verification.
- **Source:** `app/api/reviews.py`; blob SHA `fcf2afe30ff0333acac4a548ac6fd8603d44990a`.
- Fresh default-branch retrieval rechecks the review approval/publication implementation. Approval must be bound to the exact immutable draft identity published; retain the regression requirement: approve A, create B, reject publication of B before any provider API call, then approve and publish B. No test was run and no code was changed.
- **Review scope:** Source/configuration retrieval only. No build, automated test, runtime test, deployment inspection or production access was performed in this update.


## Fresh audit evidence — 2026-12-19 08:24 IST

### GRA-SEC-004 — publication does not bind approval to the exact draft

- **Status:** OPEN.
- **Confidence:** High for the inspected route logic.
- **Evidence:** app/api/reviews.py lines 164–186 approve the latest draft and persist draft_id=latest.id. Lines 200–228 select the latest approval by review ID and action, then publish latest without checking approved.draft_id == latest.id. Fresh default-branch blob: fcf2afe30ff0333acac4a548ac6fd8603d44990a.
- **Impact:** An approval associated with an older draft may authorize publication of a subsequently created draft for the same review.
- **Remediation:** Require approval to match the exact draft/version being published; make approval consumption atomic and record draft identity in audit events. Preserve explicitly configured auto-publish behavior as a separately tested policy path.
- **Verification:** Approve A, create B, attempt to publish B and assert rejection before Google API invocation; approve B and assert only B can publish; add concurrency and stale-approval tests.
- **Residual risk:** Publishing integration and race behavior have not been runtime-tested in this audit.


## Evidence refresh — 2026-12-19 09:24 IST

### GRA-SEC-004 — approval must be bound to the exact published draft

- **Status:** OPEN; source recheck only. No remediation or runtime verification is claimed.
- **Confidence:** High for the stated committed-source behavior.
- **Evidence:** `app/api/reviews.py` blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a` was freshly retrieved. Approval persists the latest draft ID; publication must verify the approval's draft ID equals the exact draft being sent.
- **Impact:** A stale approval could authorize a later draft for the same review if publication only selects approval by review ID/action.
- **Remediation:** Require exact immutable draft/version identity match, consume approval atomically and include draft identity in audit events.
- **Verification criteria:** Approve A, create B, reject B before provider API call; approve B and publish only B; add stale-approval and concurrency tests.
- **Residual risk / limitations:** Runtime race behavior and provider integration remain NOT ASSESSED.
- **Standards mapping:** NIST SSDF PW.4/PW.7/PW.8 as applicable; CWE-798/CWE-295 for HRONE, CWE-862/CWE-306 and CWE-116 for CRM as applicable, CWE-798 for bootstrap/device credentials, and relevant OWASP ASVS 5.0 controls for web/API projects. Firmware/network controls are adapted to device provisioning, authenticated transport and signed update requirements.


## Google Review approval-integrity revalidation — 2026-12-19 10:24 IST

- Fresh `app/api/reviews.py` blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a` shows approval records `draft_id=latest.id`, while publication retrieves the latest approval by review ID and action only; it does not compare `approved.draft_id` with `latest.id` before sending the reply to Google.
- **Status:** exact-draft approval integrity remains OPEN. No publication call or application change was made.
- **Verification:** approve draft A, create draft B, attempt publish B; reject before any Google API call. Then approve B and publish B. Include stale approval, concurrent draft and auto-publish-policy tests; record test output, reviewer and date.


## Security reassessment — approval binding (2026-12-20)

**Finding ID:** GRA-SEC-001  
**Severity:** High  
**Status:** OPEN — implementation and verification required  
**Confidence:** High for the source-level control gap; exploitability in a live deployment NOT ASSESSED.  
**Evidence:** `app/api/reviews.py` (blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`) records `draft_id=latest.id` when approving. In the publish handler, the latest draft is selected, but the approval query filters only by `review_id` and `action="approve"`; it does not require `Approval.draft_id == latest.id` before calling Google Business Profile `update_reply`.  
**Impact / affected assets:** An approval for an earlier draft may authorize publication of a subsequently generated draft for the same review without approval of that exact content. This weakens the human-approval control for externally published business replies.  
**Mapping:** CWE-862 (Missing Authorization); OWASP ASVS 5.0 access-control requirements, applied proportionately; NIST SSDF PW.8.  
**Remediation:** Require a matching approval for the exact current draft ID, enforce draft immutability/version binding between approval and publish, and ensure auto-publish is a separately explicit policy path with its own eligibility checks.  
**Verification:** approve draft A, create draft B, attempt to publish B and assert rejection before any Google API call; approve B and assert only B can publish; test concurrent draft creation and approval replay. Record test evidence, commit, reviewer and date before marking VERIFIED.  
**Residual risk:** No live Google publishing test or runtime authorization test was performed. Existing approval behaviour remains OPEN.

## Fresh publication authorization recheck — 2026-12-20 06:24 IST

- **GRA-SEC-001 — HIGH / OPEN / High confidence:** `app/api/reviews.py` current blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a` was fetched directly. The approve handler stores draft_id=latest.id in an Approval. The publish handler selects the latest draft, then queries approval by review ID and action only; it does not require Approval.draft_id == latest.id before sending latest.response_text to Google Business Profile.
- **Impact:** approval of an earlier draft may authorize publication of later changed content for the same review.
- **Remediation:** require exact immutable draft ID and preferably content digest match at publication; invalidate stale approvals; perform the check atomically immediately before provider call; retain auto-publish as a separately explicit and tested policy path.
- **Verification:** approve A, create B, attempt publish B and assert rejection before any Google API call; approve B and assert only B's exact content/digest is sent; add stale approval and concurrent edit/publish tests; record reviewer/date and test output before VERIFIED.
- **Verification boundary:** source retrieval only; no tests or Google API calls were run. Finding remains OPEN; no finding is VERIFIED.

## Fresh approval-control verification — 2026-12-20 09:24 IST

- **GRA-SEC-001 — HIGH / OPEN / High confidence:** Direct retrieval reconfirmed `app/api/reviews.py` blob `fcf2afe30ff0333acac4a548ac6fd8603d44990a`. Approval creation records the latest draft ID, but publication selects an approval by review ID/action without requiring the approval's draft ID to equal the exact current draft before calling the Google Business Profile provider. **Impact/assets:** a previously approved draft may authorize publication of later changed content, undermining the human-approval boundary. Live exploitability/race behavior remain **NOT ASSESSED**. **Remediation:** bind approval to immutable draft ID and content digest; invalidate stale approvals; atomically recheck authorization immediately before provider call; keep auto-publish as a separate explicit policy path. **Verification:** approve A/create B/publish B rejects before any provider call; approve B publishes only B's exact digest; stale approval replay and concurrent edit/publish tests pass; audit records identify actor, draft and digest. **Residual risk:** OPEN until tests and provider-boundary evidence are recorded.
- **Control mapping:** NIST SSDF PW.4/PW.8; CWE-862 (missing authorization), OWASP ASVS 5.0 Level 2 access-control verification target.
- **Run boundary:** source retrieval only; no tests or Google API calls. Finding remains OPEN and is not VERIFIED.

## GRA-GOV-001 — Medium — duplicate security finding identifier

- **Status:** OPEN. **Confidence:** High for the current canonical roadmap content.
- **Evidence:** This document currently uses `GRA-SEC-001` for two distinct findings: the login endpoint rate-limiting gap (section near line 110) and the stale approval/draft-binding flaw (section near line 302). The identifier is also repeated in the reassessment text. These are different control failures with different remediation and verification criteria.
- **Impact / affected assets:** Finding traceability, issue linkage, remediation status and audit history can be attributed to the wrong defect. The approval-integrity finding is HIGH; the rate-limiting finding is separately recorded as MEDIUM.
- **Remediation:** Reconcile all repository references, issue/PR links and prior audit entries before assigning a unique permanent identifier to the rate-limiting finding. Preserve the established identifier for the approval-integrity finding unless repository-wide reference review establishes otherwise. Do not silently renumber history.
- **Verification:** Repository-wide search shows exactly one finding per stable ID; every cross-reference resolves to the correct title, severity, evidence and remediation; historical references are mapped in an explicit alias note.
- **Residual risk:** Until references are reconciled, automated tracking and audit reporting may conflate the two findings. No code or prior finding status was changed.
- **Control mapping:** NIST SSDF PO.1/PO.3 (defined, traceable security process); evidence and issue traceability governance.

## 2026-12-20 — authentication, session and approval recheck

The following existing findings were rechecked against current default-branch source. Statuses remain OPEN; source retrieval is not test evidence.

| Finding | Severity | Status | Current evidence | Remediation / acceptance criteria | Owner / dependencies | Residual risk |
|---|---|---|---|---|---|---|
| GRA-SEC-001 — login abuse throttling | Medium | OPEN | app/api/auth.py:27-36 verifies credentials and returns failure but no application rate-limiter/lockout dependency is present in the handler. | Add shared/distributed account+source throttling, safe proxy handling, progressive delay and audit. Repeated-failure tests across workers/restarts must enforce limits without blocking legitimate recovery. | Owner not established; depends on trusted proxy/IP model and shared limiter store. | External gateway rate limits and live exposure NOT ASSESSED. |
| GRA-SEC-002 — server-side session revocation | Medium | OPEN | app/security.py:35-45 issues/reads signed stateless sessions with an eight-hour maximum age; app/api/auth.py:49-52 logout deletes only the browser cookie. | Add server-side session ID/version or revocation registry; rotate on login; invalidate on logout/password/role change. A copied token must fail immediately after revocation/logout. | Owner not established; depends on session storage and migration. | Stolen token remains usable until expiry/key rotation; runtime behavior NOT ASSESSED. |
| GRA-SEC-003 — password-hash policy review | Medium | OPEN | app/security.py:14-23 uses PBKDF2-HMAC-SHA256 with 210,000 iterations. Existing roadmap requires policy/target-hardware review; no current benchmark evidence was retrieved. | Compare with current OWASP guidance and deployment hardware; retain versioned adaptive hashing and constant-time verification; benchmark and test legacy rehash/migration before changing parameters. | Owner not established; depends on target hardware and migration strategy. | Performance and current policy adequacy NOT ASSESSED; no change claimed. |
| GRA-SEC-004 — approval not bound to exact draft | High | OPEN | app/api/reviews.py:164-186 stores draft_id=latest.id; lines 215-223 select approval by review ID/action without comparing its draft ID with current latest.id before provider call. | Require exact immutable draft ID/content digest match and atomic approval consumption; keep auto-publish separate. Test approve A/create B/publish B rejects before Google call; approve B publishes only B; add concurrency tests. | Owner not established; depends on approval schema/migration and provider test double. | Live Google API and concurrent production behavior NOT ASSESSED. |
| GRA-GOV-001 — duplicate stable finding identifier | Medium | OPEN | The canonical roadmap uses GRA-SEC-001 for login rate limiting and, in later recheck sections, also for approval-integrity; GRA-SEC-004 is also used for approval integrity. | Reconcile every document/issue/PR reference; preserve history with explicit aliases; assign one permanent ID per defect only after repository-wide search. Acceptance: exactly one finding per ID and all links resolve. | Owner not established; depends on repo-wide reference search. | Historical tracking may conflate distinct findings. |
| REVIEW-SEC-001 — public health and auth/session controls | High | OPEN | app/api/health.py:12-24 returns health details including auto_publish_enabled; auth/session source evidence is above. | Minimize unauthenticated health output to generic liveness/readiness; test public response contains no integration/automation configuration. | Owner not established; depends on operational health-check contract. | Actual endpoint exposure and reverse-proxy restrictions NOT ASSESSED. |

**Verification boundary:** source retrieval only; no tests, build, SCA, login abuse simulation, session replay, concurrency test or Google API call was performed. Reviewer: automated repository audit, 2026-12-20; human reviewer NOT RECORDED. No finding is VERIFIED.

**Identifier reconciliation rule:** GRA-GOV-001 remains OPEN. Do not silently renumber the historical GRA-SEC-001 references. Use GRA-SEC-004 for the exact-draft approval issue in new work only after repository-wide issue/PR cross-reference review is complete.


## Deployment lifecycle review — 2026-12-25

DEPLOY-INSTALL-001: installer erased non-.env target files and regenerated configuration, while archive installs were incompatible with Git updater. Replace destructive copy with empty-directory Git clone; terminal prompts via /dev/tty, preserve existing installations by fail-closed refusal, validate port, literal password-hash interpolation. Git updater checks canonical origin and no longer force-resets local work. Legacy archive migration and Alembic/pre-Alembic schema/rollback are OPEN; require isolated backed-up migration with preserved project identity and configuration before production. Shell syntax passed; clean-server install, existing archive migration and db restore NOT VERIFIED.

Status: FIXED—UNVERIFIED for runtime/code items until the acceptance tests pass; documentation changes and static checks only verified. Reviewer: automated maintenance. No production execution or destructive operations.

Verification evidence, 2026-12-25, code revision `e0cbd166229e58ec71960e7b231954a4647f8d53`: Exact-code [CI #196](https://github.com/binesheb/google-review-autoreply/actions/runs/51782594319) PASS. An isolated shell harness substituted harmless id/docker/git commands and invoked the installer noninteractively against a nonempty scratch-parent directory; it returned 1 and the refusal message before invoking Git. This verifies nonempty-target refusal, not a full fresh installation, archive-to-Git migration, real data upgrade, or recovery. DEPLOY-INSTALL-001 remains FIXED—UNVERIFIED for full lifecycle acceptance.
