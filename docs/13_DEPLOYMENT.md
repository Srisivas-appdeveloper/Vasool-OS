# Vasool OS CI/CD and DevOps Architecture

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Approved architecture baseline |
| Owner | Vasool OS Platform Engineering |
| Last updated | 2026-07-24 |
| Next review | 2026-10-24 |
| Repository model | Monorepo |
| Environments | Development, Staging, Production |
| Applies to | Flutter mobile, FastAPI backend, Admin Panel, Marketing Website, shared infrastructure |

This document defines the delivery architecture and required controls. It does
not create workflows, provision infrastructure, choose a cloud provider, or
authorize production deployment before the documented readiness gates pass.

## 1. Objectives

The delivery system must:

- give every pull request fast, reproducible, path-aware feedback;
- prevent unreviewed or unverified code from reaching protected environments;
- build each deployable artifact once and promote the same immutable artifact;
- keep secrets out of source, logs, caches, artifacts, and container layers;
- make staging production-like without sharing production data or credentials;
- deploy backend and web surfaces without user-visible interruption;
- release mobile builds through controlled internal, beta, and production
  tracks;
- detect failed releases quickly and roll back safely;
- preserve database integrity across backward-compatible migrations;
- produce traceable artifacts, SBOMs, provenance, deployment records, and audit
  evidence;
- restore critical services and data within explicit recovery objectives;
- scale from a disciplined Docker Compose baseline to Terraform-managed
  multi-node/cloud infrastructure.

Minimal manual intervention means automation performs repeatable work while
humans retain approval for production, mobile-store rollout, destructive data
operations, and security exceptions.

## 2. Architecture Principles

1. **Build once, promote by digest.** Staging and production use the exact image
   or static artifact verified by CI.
2. **Trunk is releasable.** `main` stays protected and should remain deployable.
3. **Short-lived branches.** Feature branches integrate quickly; long-lived
   environment branches are avoided.
4. **Least privilege by job.** CI validation cannot deploy; deployment jobs get
   only environment-scoped credentials.
5. **No shared secrets when federation exists.** GitHub OIDC is preferred over
   long-lived cloud/registry credentials.
6. **Production data stays in production.** Staging uses synthetic or
   irreversibly anonymized fixtures.
7. **Migration compatibility precedes traffic.** Database changes use
   expand/migrate/contract sequencing.
8. **Health is more than process existence.** Readiness, dependency checks,
   smoke tests, metrics, logs, and business-safe probes govern promotion.
9. **Rollback is designed before release.** Each artifact and schema change has
   an explicit recovery path.
10. **Evidence over ceremony.** Review, checks, attestations, backups, restore
    tests, and deployment outcomes are recorded automatically.
11. **No secrets in Git.** Example configuration contains names and safe local
    values only.
12. **Infrastructure changes are reviewed like application changes.**

## 3. Current Repository Baseline

The monorepo currently contains:

```text
/
├── mobile/        Flutter application
├── backend/       FastAPI, Alembic, Dockerfile, tests, Nginx baseline
├── admin/         Reserved for the Admin Panel implementation
├── website/       Reserved for the Marketing Website implementation
├── docs/          Product and architecture source of truth
├── branding/      Design tokens and approved brand assets
├── .github/       Workflows, templates, ownership, automation
├── docker-compose.yml
└── .env.example
```

`mobile/` and `backend/` are implemented foundations. `admin/` and `website/`
are specified but not yet implemented. Their workflows remain inactive until a
package manifest, lockfile, test/build scripts, and ownership are approved.
CI must not use empty success jobs to imply that absent applications were
validated.

The current root Compose file is a local-development topology. Its API command
runs Alembic before application startup. Production must replace that behavior
with one explicit migration job; multiple API replicas must never race the same
migration.

## 4. Target Delivery Architecture

```mermaid
flowchart LR
    DEV["Developer workstation"] --> PR["Feature PR"]
    PR --> CI["GitHub Actions CI\npath detection + quality gates"]
    CI --> SEC["Security gates\nSAST, dependency, secret,\ncontainer and IaC scans"]
    SEC --> MERGE["Protected main"]

    MERGE --> BUILD["Release builders\nmobile + OCI + static web"]
    BUILD --> REG["Immutable artifact stores\nGHCR + GitHub artifacts"]
    BUILD --> ATTEST["SBOM + provenance\nchecksums + release metadata"]

    REG --> STAGE["Staging environment\nauto deploy by digest"]
    ATTEST --> STAGE
    STAGE --> VERIFY["Migration rehearsal\nsmoke + integration + UAT"]
    VERIFY --> APPROVE{"Production approval"}

    APPROVE --> PROD["Production deployment\nprotected environment"]
    PROD --> CF["Cloudflare\nDNS, CDN, WAF, TLS"]
    CF --> NGINX["Nginx origins\nblue/green application pools"]
    NGINX --> API["FastAPI replicas"]
    NGINX --> ADMIN["Admin static/server runtime"]
    NGINX --> WEB["Marketing static/server runtime"]
    API --> PG["PostgreSQL HA + PITR"]
    API --> REDIS["Redis HA/cache coordination"]

    PROD --> OBS["Sentry + uptime + logs\nmetrics/alerts"]
    OBS --> ROLLBACK{"Release health"}
    ROLLBACK -->|"failed"| PREV["Previous image/config\nor forward recovery"]
    PREV --> PROD

    BUILD --> MOBILE["Play internal → beta → production\niOS future"]
```

## 5. Monorepo Strategy

### 5.1 Ownership

`CODEOWNERS` must assign:

| Path | Required owner groups |
|---|---|
| `/mobile/**` | Mobile maintainers; Security for auth/storage/signing changes |
| `/backend/**` | Backend maintainers; Database owner for migrations |
| `/admin/**` | Web Admin maintainers; Security for privileged workflows |
| `/website/**` | Website/Growth maintainers; Privacy for analytics/forms |
| `/docs/**` | Product/Architecture owner for canonical documents |
| `/.github/**` | Platform Engineering and Security |
| `/docker-compose*.yml`, Dockerfiles, Nginx | Platform Engineering and owning service |
| `/infra/**` future Terraform | Platform Engineering and Security |
| secret/identity/access policy | Security plus Platform Engineering |

The author cannot be the only approving owner for a protected-path change.

### 5.2 Change detection

One always-running `changes` job calculates affected domains:

- `mobile`;
- `backend`;
- `admin`;
- `website`;
- `docs`;
- `infrastructure/shared`.

Shared files can fan out to multiple domains. Examples:

- root Compose or `.github` change → all relevant CI;
- API/OpenAPI change → backend, mobile contract checks, admin contract checks;
- design tokens → mobile, admin, website;
- database schema/migration → backend plus migration tests;
- deployment/security document → docs and architecture validation.

A final required `ci/gate` job always runs and fails if any required affected
job failed or was unexpectedly absent. Branch protection must require this
stable check rather than dynamic job names that can be skipped by path filters.

### 5.3 Dependency boundaries

- Each application owns its lockfile and build/test scripts.
- Root automation orchestrates but does not hide application commands.
- Generated API clients or design-token outputs must be reproducible and checked
  for drift.
- Cross-application breaking changes require compatibility tests and an
  approved release plan.
- Toolchain versions are stored in reviewed version files, not only mutable
  action defaults.

## 6. Branch and Pull Request Strategy

### 6.1 Branches

| Branch/ref | Purpose | Lifetime | Deployment |
|---|---|---|---|
| `main` | Protected integration trunk | Permanent | Staging automatically |
| `feature/<scope>` | Product/architecture feature | Days, not months | Optional isolated preview |
| `fix/<scope>` | Non-emergency correction | Short | Optional preview |
| `hotfix/<scope>` | Production incident fix | Incident duration | Staging then expedited production |
| `release/<component>/<version>` | Exceptional stabilization/store coordination | Short, time-boxed | Release candidate only |
| signed component tag | Immutable release record | Permanent | Production/store promotion |

There is no permanent `develop` branch. Development is local/ephemeral, staging
tracks `main`, and production tracks approved release tags/digests. This avoids
merge drift among environment branches.

### 6.2 Pull request workflow

1. Create a short-lived branch from current `main`.
2. Open a draft PR early with scope, risk, testing, data/migration, security,
   observability, rollout, and rollback notes.
3. CI determines affected domains and runs required checks.
4. CODEOWNERS review protected paths.
5. Resolve review comments; dismiss stale approvals after material changes.
6. Convert to ready only when checks, documentation, and release impact are
   complete.
7. Merge through the approved strategy.
8. Delete the branch after merge.
9. Automatic staging deployment validates the merged commit.

PRs from forks/untrusted contexts use `pull_request` with read-only permissions
and no secrets. `pull_request_target` must not checkout or execute untrusted PR
code.

### 6.3 Review policy

- At least one approving maintainer for normal changes.
- Two approvals for authentication, authorization, tenant isolation, financial
  integrity, migrations, secrets, workflows, infrastructure, signing, and
  production configuration.
- One approval must be from the relevant CODEOWNER.
- Security approval for trust-boundary or secret/access changes.
- Database owner approval for destructive, locking, or data-rewrite migrations.
- Product/Architecture approval for API/domain contract changes.
- Authors cannot approve their own protected-environment deployment.
- Conversations must be resolved; approval is dismissed on new material commits.

### 6.4 Merge strategy

Default: **squash merge** into `main`.

- Produces one intentional change per PR.
- PR number is included in the final commit.
- Merge commits are disabled for normal features.
- Rebase merge may be allowed for curated release/version commits.
- Force-push to `main` and tag deletion are prohibited.

### 6.5 Branch protection/rulesets

Protect `main`, `release/**`, and release tags:

- pull request required;
- required approvals and CODEOWNERS;
- required `ci/gate`, security, build, and policy checks;
- branch must be current before merge;
- conversation resolution required;
- force-push and deletion disabled;
- linear history where compatible with the merge strategy;
- administrator bypass disabled or limited to audited break-glass;
- signed commits/tags become required after key lifecycle is operational;
- action usage allowlisted and pinned to full commit SHAs.

## 7. Versioning and Release Identity

### 7.1 Independent component versions

The monorepo uses Semantic Versioning per deployable component:

```text
backend-v1.4.0
admin-v1.2.0
website-v1.6.3
mobile-v1.3.0+42
```

- `MAJOR`: incompatible public API/data/behavior contract.
- `MINOR`: backward-compatible capability.
- `PATCH`: backward-compatible correction.
- Mobile build number monotonically increases independently from marketing
  version.
- Pre-releases use `-rc.1`, `-beta.1`, or `-alpha.1`.

Infrastructure modules and migration bundles also carry immutable revision
identities even when not marketed.

### 7.2 Source and artifact identity

Every artifact records:

- component version;
- Git commit SHA;
- repository/ref;
- build/run ID and time;
- toolchain versions;
- dependency lock digest;
- artifact digest/checksum;
- SBOM/provenance reference;
- target API/schema compatibility;
- release notes.

Container tags are convenient aliases; deployment uses the immutable OCI digest.

### 7.3 Compatibility

- Backend maintains the approved `/api/v1` compatibility window.
- Mobile releases may remain in the field for months; backend changes must
  support the documented minimum mobile version or use an approved forced-
  upgrade policy.
- Admin and Website can deploy frequently but cannot assume a backend contract
  before staging verification.
- Database rollouts support both current and immediately previous application
  versions through the rollback window.

## 8. Environment Strategy

### 8.1 Environment matrix

| Property | Development | Staging | Production |
|---|---|---|---|
| Purpose | Local engineering and fast feedback | Production-like QA/UAT/release verification | Customer service |
| Trigger | Manual/local, PR preview optional | Merge to `main` | Approved component release tag/digest |
| Data | Seeded synthetic fixtures | Synthetic or irreversibly anonymized test data | Real tenant data |
| Infrastructure | Docker Compose + local Flutter tools | Isolated production-like stack | HA protected stack |
| Debug | Allowed locally; never real secrets | Off by default | Off |
| API docs | Local on; staging restricted | Restricted | Disabled/restricted per policy |
| Access | Developer machine | VPN/Access policy and named users | Least privilege, audited |
| Secrets | `.env` ignored, local-only | Staging secret scope | Production secret scope |
| Deploy approval | None | Automatic after CI or QA policy | Required reviewers/no self-approval |
| Retention | Disposable | Bounded | Legal/operational policy |
| Monitoring | Console/Sentry dev project optional | Full pipeline, lower paging | Full paging and SLOs |

### 8.2 Development

Development uses:

- root Docker Compose for PostgreSQL, Redis, API, and Nginx;
- Flutter debug builds with explicit development application ID/API origin;
- mock/fake external providers behind interfaces only;
- deterministic seed data;
- local mail/push/payment simulators that cannot be selected in production;
- hot reload/reload;
- local TLS where integration behavior needs it;
- pre-commit/IDE checks matching CI commands.

Mocks never replace domain tests or leak into release artifacts. Environment
selection is compile/build-time and server validated.

### 8.3 Pull request previews

Admin/Website previews may be created for same-repository trusted PRs:

- unique unguessable URL;
- `noindex`;
- synthetic data;
- no production secrets, CRM, analytics, email, or payment integrations;
- automatic expiration after PR close;
- access control for Admin previews;
- deployment record linked to the PR.

Backend preview environments are optional due to database cost; contract tests
and ephemeral service containers are the baseline.

### 8.4 Staging

Staging is production-like in:

- Ubuntu/container runtime and architecture;
- Nginx/Cloudflare-like routing and TLS behavior;
- PostgreSQL/Redis major versions and extensions;
- migration process;
- environment/config structure;
- logging, Sentry, metrics, health checks, backup/restore flow;
- artifact promotion by digest.

It is isolated in network, credentials, domains, databases, object storage,
Sentry project, notification providers, and encryption keys. Production data is
not copied to staging unless irreversibly anonymized through an approved process.

### 8.5 Production

Production requires:

- at least two application origins/failure domains for actual HA;
- protected database and Redis services with replication/failover appropriate to
  their state criticality;
- Cloudflare proxy/WAF/DDoS/TLS controls;
- origin firewall and authenticated origin traffic where available;
- immutable application artifacts;
- separate one-shot migration;
- blue/green application pools;
- centralized logs, errors, metrics, uptime, and paging;
- encrypted tested backups;
- approved rollback/runbooks.

A single Ubuntu host running Docker Compose is not highly available: host,
network, disk, or daemon failure takes down the service. It is acceptable only
for early non-critical staging or a documented production pilot with explicit
risk acceptance. Zero-downtime/HA claims require multi-node origins or a
managed orchestrator.

## 9. GitHub Actions Architecture

### 9.1 Workflow inventory

```text
.github/workflows/
├── pr-gate.yml
├── mobile-ci.yml
├── backend-ci.yml
├── admin-ci.yml
├── website-ci.yml
├── docs-policy.yml
├── security-scheduled.yml
├── build-release.yml
├── deploy-staging.yml
├── deploy-production.yml
├── release-mobile.yml
├── backup-verify.yml
└── disaster-recovery-drill.yml
```

Reusable workflows may centralize setup, OCI build, scanning, artifact upload,
and deployment recording. Reuse must not create a privileged workflow callable
with uncontrolled inputs.

### 9.2 Trigger model

| Workflow | Trigger |
|---|---|
| PR gate | `pull_request` opened/synchronize/reopened/ready |
| Component CI | Called after path detection; manual dispatch for diagnostics |
| Scheduled security | Daily/weekly schedule plus manual |
| Release build | Signed/approved version tag or release workflow |
| Staging deploy | Successful build from `main` |
| Production deploy | Approved release artifact and protected environment |
| Mobile release | Approved mobile tag/manual promotion |
| Backup verification | Scheduled plus manual |
| DR drill | Quarterly manual/scheduled coordination |

CI uses concurrency to cancel superseded PR validation while deployment
concurrency permits only one active deployment per component/environment.
Production deployments queue rather than silently overlap.

### 9.3 Workflow security

- Default `GITHUB_TOKEN` permissions are read-only.
- Each job declares only needed permissions.
- Only deployment/attestation jobs request `id-token: write` or artifact/package
  write.
- External actions are allowlisted and pinned to full immutable commit SHA.
- Dependabot/Renovate updates action SHAs with review.
- Untrusted PR jobs never receive repository/environment secrets.
- Shell commands quote contexts; untrusted values arrive through environment
  variables, not interpolated scripts.
- Cache keys include lockfile/toolchain/platform digest; caches never contain
  secrets or signing keys.
- Artifacts have explicit names, checksums, retention, and access.
- Self-hosted runners are avoided initially; if introduced, they are ephemeral,
  isolated, single-job, patched, and cannot share production network access with
  untrusted builds.
- Workflow changes require Platform/Security review.

### 9.4 Common PR gate

Every PR runs:

1. repository/path classification;
2. forbidden file/secret pattern checks;
3. dependency lockfile policy;
4. relevant component workflows;
5. documentation/link/schema policy where affected;
6. dependency review for lockfile changes;
7. CodeQL/SAST where supported;
8. final `ci/gate`.

No deploy occurs from PR validation.

## 10. Flutter Mobile Workflow

### 10.1 Toolchain

- Flutter stable version pinned in a reviewed version file/action input.
- Dart version follows pinned Flutter; `pubspec.lock` is committed.
- Java/Android SDK/Gradle versions are pinned.
- CI starts from a clean runner and uses lockfile-aware caches.

### 10.2 Pull request jobs

| Job | Required behavior |
|---|---|
| Dependency restore | `flutter pub get` with committed lockfile; license/security policy |
| Generated-code drift | Run approved build runner command and fail on Git diff |
| Format | `dart format --output=none --set-exit-if-changed .` |
| Analyze | `flutter analyze --fatal-infos --fatal-warnings` |
| Unit tests | `flutter test` with coverage and deterministic locale/time |
| Widget tests | Widget/golden tests on pinned rendering environment |
| Integration smoke | Emulator/device test for critical bootstrap/auth/offline path on main/nightly |
| Debug APK | Build unsigned/non-production debug APK for trusted PR/main |
| Artifact | Upload APK, test/coverage reports, logs with short retention |

Coverage does not replace behavior. Domain layer target remains above 90%;
repository-wide thresholds must be set after coverage ownership is measured and
cannot be reduced silently.

### 10.3 Release build

Release jobs:

- verify clean signed/approved mobile tag;
- run all tests/analyze/format again;
- inject non-secret environment identifiers through reviewed build config;
- retrieve Android signing material only after protected-environment approval;
- build APK for controlled distribution if required;
- build AAB for Play;
- generate mapping/native symbols;
- sign and verify package/certificate/application ID/version;
- create checksums, SBOM/dependency inventory, provenance where tooling allows;
- upload immutable artifacts and symbols;
- create release notes from approved changes.

Signing keys never enter a general CI job. The preferred roadmap is managed
signing/Play App Signing with a tightly controlled upload key. Base64 secrets
in GitHub are a transitional mechanism, not a long-term key-management design.

### 10.4 Android promotion

```text
Signed AAB
→ Play Internal Testing
→ automated install/smoke + QA
→ Closed Beta
→ UAT and crash/performance review
→ Production approval
→ staged rollout (small cohort)
→ expand while health is good
→ 100%
```

Rollback for mobile usually means halt rollout and issue a fixed higher build;
already-installed binaries cannot be remotely replaced. Server feature flags and
API compatibility provide containment without disabling core offline access.

### 10.5 iOS future

Use a macOS runner, pinned Xcode, App Store Connect API key, automatic/manual
signing ADR, separate bundle IDs, TestFlight internal/external groups, symbol
upload, review metadata, and phased App Store release. Secrets/certificates are
environment protected. iOS jobs remain absent until the Apple account, signing,
privacy manifest, and ownership are approved.

## 11. FastAPI Backend Workflow

### 11.1 Toolchain

- Python 3.13 pinned to the supported patch line.
- A reproducible dependency lock is required before production; current version
  ranges in `pyproject.toml` are insufficient alone.
- The lock-tool choice (`uv`, pip-tools, or equivalent) requires one ADR.
- PostgreSQL 17 and Redis 7.4 service containers match the current baseline.

### 11.2 Pull request jobs

| Job | Commands/outcomes |
|---|---|
| Install | Create isolated environment from the approved lock |
| Lint/format | `ruff check` and `ruff format --check` |
| Type check | strict `mypy app tests` |
| Unit tests | fast isolated tests with coverage threshold |
| Integration tests | real PostgreSQL/Redis containers, FastAPI client, auth/session flows |
| Migration checks | one Alembic head, upgrade empty DB to head, schema smoke, rollback test where supported |
| Contract checks | generated OpenAPI matches committed contract or approved diff |
| Package build | build wheel/sdist and inspect metadata |
| Docker build | BuildKit multi-stage image |
| Image test | start image, verify `/health/live` and `/health/ready`, non-root user |
| Security | dependency, SAST, secret, Dockerfile, image OS/package scans |

The current `make check` (Ruff, mypy, pytest) is the local/CI behavioral
baseline and is extended rather than replaced.

### 11.3 Image build

- Multi-stage build.
- Base image pinned by digest after a maintained update process.
- Non-root UID/GID.
- No compiler/package manager/cache/secrets in final image.
- OCI labels include source/revision/version/licenses.
- Build secrets use BuildKit secret mounts, never `ARG`/`ENV`.
- Image is scanned before push and again continuously in the registry.
- Critical/high vulnerabilities block release unless an owned, expiring security
  exception exists.
- Attach SPDX SBOM and maximum practical provenance attestation.
- Sign/attest image in the supply-chain roadmap.

### 11.4 Migration pipeline

Production migration is a protected one-shot job:

1. verify artifact, migration checksum, current revision, and single head;
2. verify backup/PITR freshness;
3. acquire a deployment/migration lock;
4. run preflight against staging/prod metadata;
5. execute backward-compatible expansion;
6. record duration/result/revision;
7. run schema/readiness smoke;
8. release lock;
9. deploy compatible application.

API containers do not run `alembic upgrade head` on every production startup.

## 12. Admin Panel Workflow

Activated when `/admin` has an approved TypeScript project, pinned Node LTS,
package-manager version, and committed lockfile.

### 12.1 Pull request

- frozen dependency install (`npm ci` or chosen manager equivalent);
- TypeScript type check;
- lint and format check;
- unit/component tests;
- accessibility component/page tests;
- production build;
- API client/contract drift test;
- bundle-size and route budget;
- security/dependency scan;
- end-to-end smoke for authentication/tenant boundary on main/staging.

### 12.2 Deployment

If static:

- build once;
- upload immutable versioned assets;
- publish HTML/config atomically;
- set hashed assets long-cache and HTML short/no-cache;
- purge only changed HTML/routes.

If server-rendered Next.js:

- containerize the minimal standalone runtime;
- follow the same digest, health, blue/green, scan, and rollback model as Backend.

Admin deployment is continuous to Staging from `main`; Production requires the
protected environment because it is a privileged surface. “Continuous
Deployment” means automated after approval, not bypassed approval.

## 13. Marketing Website Workflow

Activated when `/website` has an approved Next.js/TypeScript project and
lockfile.

### 13.1 Pull request

- frozen install;
- type, lint, format, unit/component tests;
- production/static build;
- content schema and broken-link checks;
- sitemap/robots/canonical/metadata/structured-data validation;
- accessibility tests;
- Lighthouse/performance and bundle budgets on representative pages;
- visual regression for approved templates;
- form/consent/analytics tests without sending production leads.

### 13.2 Deployment

Prefer static generation/export where the functional specification permits:

- immutable versioned artifact;
- Cloudflare CDN;
- atomic origin upload/release pointer;
- cache purge by changed route;
- preview then production promotion;
- rollback by repointing the previous artifact.

Server-side form handling is a separate backend/edge service with secret,
rate-limit, audit, and monitoring controls. Static site code never embeds CRM
credentials.

## 14. Documentation and Architecture Workflow

Documentation PRs run:

- Markdown formatting/style policy;
- broken internal/external link check with retry/allowlist;
- duplicate heading/required document checks;
- Mermaid syntax/render validation;
- JSON/YAML/OpenAPI/schema parsing;
- terminology guardrails;
- architecture-decision linkage;
- secret/PII scan.

Changes to API, database, security, deployment, and canonical domain documents
require their owners. Documentation-only changes do not need application builds
unless they change machine-readable contracts/tokens.

## 15. Quality Gates

### 15.1 Merge gates

Every affected change must pass:

- format/lint;
- type/static analysis;
- unit tests;
- integration tests where a boundary changes;
- coverage policy;
- build/package verification;
- dependency/secret/SAST checks;
- affected contract/schema/migration validation;
- CODEOWNERS review;
- final `ci/gate`.

### 15.2 Release gates

In addition to merge gates:

- immutable artifact exists and digest is recorded;
- SBOM/provenance/checksum generated;
- vulnerability policy passes;
- staging deployed from the same digest;
- migration rehearsed;
- smoke/end-to-end/UAT passes;
- observability dashboards and alerts are ready;
- backup/PITR freshness passes;
- rollback artifact/runbook verified;
- release notes and compatibility statement approved;
- production environment approval granted.

### 15.3 Exceptions

An exception includes:

- exact failed control and evidence;
- business reason;
- risk and affected environments;
- compensating control;
- owner/approver;
- expiration no longer than one release cycle unless Security approves;
- follow-up issue.

Exceptions cannot waive tenant isolation, secret exposure, artifact identity,
financial integrity, backup availability, or unreviewed production access.

## 16. Artifact and Registry Strategy

| Artifact | Store | Identity | Default retention |
|---|---|---|---|
| Backend OCI image | GHCR initially | Digest + semantic tag + commit SHA | Supported releases plus rollback window |
| Admin OCI/static | GHCR/object store | Digest/checksum + version | Same |
| Website static | Versioned object store/artifact | Manifest checksum + version | Current plus rollback history |
| Android AAB/APK | GitHub release/artifact + Play | Version/build + checksum | Policy/app-store retention |
| Test/coverage | GitHub artifact | Run/commit/component | 14–30 days |
| Logs/screenshots | GitHub artifact | Run/job/test | 7–14 days; no sensitive data |
| SBOM/provenance | Registry/release attestation | Artifact digest | Artifact lifetime |

Artifact retention follows operational and legal needs. CI artifacts are not a
backup system.

## 17. Docker Architecture

### 17.1 Local Compose

Services:

- `postgres`;
- `redis`;
- `api`;
- `nginx`;
- future `admin`;
- future `website`;
- optional local mail/provider simulators.

Use named volumes, health checks, explicit networks, safe local port exposure,
profiles for optional services, and `.env` ignored by Git. Developers can reset
local data deliberately; scripts must never target an unresolved/broad path.

### 17.2 Production topology

```mermaid
flowchart TB
    CF["Cloudflare edge"] --> LB["Origin load balancing / health"]
    LB --> O1["Ubuntu origin A\nNginx + blue/green app pools"]
    LB --> O2["Ubuntu origin B\nNginx + blue/green app pools"]
    O1 --> PG["PostgreSQL primary/standby\nWAL archive + backups"]
    O2 --> PG
    O1 --> R["Redis primary/replica or managed HA"]
    O2 --> R
    O1 --> LOG["Central logs/metrics/errors"]
    O2 --> LOG
```

Docker Compose may manage each origin’s application set, but multi-origin
traffic/failover is external. PostgreSQL and Redis are not co-located as
unprotected single containers with the only application host in HA production.

### 17.3 Container hardening

- read-only root filesystem where compatible;
- explicit writable tmpfs/volumes;
- non-root user;
- drop Linux capabilities; add only documented minimum;
- `no-new-privileges`;
- seccomp/AppArmor defaults;
- CPU/memory/PID/file limits;
- health and graceful shutdown;
- private service networks;
- no database/Redis public port;
- registry digest allowlist/admission verification roadmap;
- log rotation and disk alerts;
- rootless runtime evaluation.

### 17.4 Configuration

Images contain environment-independent code. Runtime config comes from
environment variables or mounted secret files. Configuration is validated at
startup and fails closed for missing production values.

## 18. Nginx and Cloudflare

### 18.1 Request path

```text
Visitor/App
→ Cloudflare DNS/proxy/WAF/rate controls
→ TLS Full (strict)
→ authenticated/origin-restricted HTTPS
→ Nginx
→ selected blue/green application pool
```

### 18.2 Cloudflare responsibilities

- authoritative DNS with protected account and MFA;
- CDN for Website/Admin hashed static assets;
- DDoS protection and reviewed WAF rules;
- rate/abuse controls complementary to API controls;
- Full (strict) TLS;
- zone/per-hostname Authenticated Origin Pulls with owned certificate when
  practical;
- origin IP restriction to Cloudflare and operational access paths;
- bot controls for public forms;
- health/load balancing when purchased/configured;
- cache purge automation using least-privilege token.

Cloudflare is not the only authentication or authorization layer. API responses
with private/tenant data are not publicly cached. Cache keys never vary on
untrusted tenant headers without an approved design.

### 18.3 Nginx responsibilities

- TLS at origin or upstream protected TLS;
- strict trusted proxy handling;
- request/body/header/time limits;
- security headers appropriate per application;
- correlation ID propagation;
- upstream connection/timeouts;
- rate-limit defense in depth;
- blue/green upstream selection/reload;
- static caching policy;
- access log redaction;
- health route handling.

Nginx config is tested in CI and reloaded only after syntax validation.

## 19. Secrets and Configuration Management

### 19.1 Secret classes

| Secret | Scope and controls |
|---|---|
| JWT signing keys | Per environment/key ID, rotation, never shared with CI validation |
| Database credentials | Per service/environment, least privilege, rotation |
| Redis credentials/TLS | Per environment, private network |
| Android upload/signing | Mobile production environment only, dual control |
| App Store Connect key future | Mobile iOS release only |
| Firebase server credentials | Per environment/project; client config classified separately |
| SMTP/provider credentials | Per environment, restricted sender/scope |
| Payment gateway keys future | Separate test/live, write-only, release approval |
| Cloudflare API token | Zone/resource/action minimum |
| Registry credentials | Prefer `GITHUB_TOKEN`/OIDC; no personal token |
| Sentry auth token | Build symbol/source-map upload only; DSN configured separately |
| Backup encryption/access | Backup role only, separated from application |
| Terraform/cloud credentials future | OIDC short-lived role |

Firebase mobile configuration values are not automatically secret, but service
account keys and server credentials are. Classification is documented per
provider instead of hiding public client identifiers while leaking privileged
keys.

### 19.2 Storage hierarchy

1. Cloud/managed secret manager for runtime production secrets.
2. GitHub Environment secrets for deployment bootstrap/signing when needed.
3. Repository secrets only for non-environment automation with no safer
   federation.
4. Local ignored `.env` for development.

GitHub Environments: `staging`, `production`, `play-internal`,
`play-beta`, `play-production`, and future `appstore-*`. Environment secrets
are released only to jobs referencing the environment after protection rules.

### 19.3 OIDC

Future cloud/Terraform/registry access uses GitHub OIDC:

- trust exact repository ID/owner;
- restrict environment/ref/reusable workflow identity;
- restrict audience;
- short session lifetime;
- least-privilege role;
- no pull-request trust for production;
- audit token exchange and cloud actions.

### 19.4 Rotation and incident handling

- Inventory owner, purpose, environment, creation, last rotation, expiry, and
  consumers.
- Rotate on schedule and immediately after exposure/personnel/provider risk.
- Support overlap where protocols permit.
- Test rotation in Staging.
- Revoke old credential and verify no use.
- Secret scanning alerts trigger incident response; removal from Git history
  does not replace revocation.

No workflow prints environment context wholesale. Masking is defense in depth,
not permission to log secrets.

## 20. Backend Deployment Strategy

### 20.1 Default: blue/green

```mermaid
sequenceDiagram
    participant G as GitHub Actions
    participant M as Migration Job
    participant B as Blue (current)
    participant N as Green (new)
    participant X as Nginx/LB
    participant O as Observability

    G->>N: Pull verified image by digest
    G->>M: Preflight and expand migration
    M-->>G: Revision/health success
    G->>N: Start with production config
    G->>N: Readiness + smoke + contract checks
    N-->>G: Healthy
    G->>X: Shift canary traffic to Green
    X->>N: Canary requests
    O-->>G: Error/latency/saturation signals
    G->>X: Shift all traffic to Green
    G->>B: Keep warm during observation
    O-->>G: Release healthy
    G->>B: Drain and stop after rollback window
```

### 20.2 Rolling updates

Rolling is a secondary multi-origin strategy:

- remove one origin from load balancing;
- deploy/health/smoke;
- return it and observe;
- repeat for the next origin.

Within each origin, blue/green protects local upstream switching. Do not update
all origins simultaneously.

### 20.3 Health checks

- `/health/live`: process/event loop is alive; does not query every dependency.
- `/health/ready`: PostgreSQL/Redis and required startup state are ready.
- startup: migration/config/version compatibility.
- smoke: public API route, authentication-safe behavior, headers, and a
  synthetic read path.
- synthetic business probes never create real financial records.

Load balancers route only ready instances. Health endpoints expose no secrets or
detailed internal topology.

### 20.4 Automatic rollback

During canary/observation, automation rolls traffic back for:

- readiness failure;
- error-rate/latency threshold breach;
- crash/restart loop;
- critical Sentry regression;
- database saturation/connection exhaustion;
- smoke/contract failure;
- security policy failure.

Automatic rollback switches application/config to the prior compatible digest.
It does not blindly downgrade the database. An incompatible/destructive schema
change disables automatic release and requires a forward-recovery plan.

## 21. Admin and Website Deployment

### 21.1 Admin

- Staging deploys automatically after successful main build.
- Production deployment is environment-approved.
- Atomic static artifact or blue/green SSR container.
- Version appears in support/debug metadata, not sensitive UI.
- Cache HTML/config briefly; cache hashed assets immutably.
- Roll back by previous static release pointer or container digest.
- Privileged Admin APIs remain server authorized; CDN cannot cache tenant data.

### 21.2 Website

- Staging/preview after successful build.
- Production can continuously deploy approved content/code from `main` if the
  production environment and content approvals pass.
- Static artifact promoted atomically to origin/CDN.
- Purge only affected pages/HTML; hashed assets remain immutable.
- Forms/analytics/consent receive production smoke checks.
- Rollback reactivates the previous artifact and purges affected HTML.
- Legal emergency update has a controlled fast path with review/audit.

## 22. Mobile Release Process

### 22.1 Tracks

| Track | Audience | Gate |
|---|---|---|
| Development/debug | Engineers | Local/CI only |
| Internal | Team/QA | Signed artifact, CI, basic smoke |
| Closed beta | Selected testers/customers | Internal acceptance, release notes, telemetry |
| Production staged | Small percentage/geography | Approval, compatibility, support readiness |
| Production full | All eligible users | Stable crash/performance/business metrics |

### 22.2 Release checklist

- version/build increment;
- changelog and store notes;
- backend compatibility/minimum version;
- privacy/data-safety declarations;
- permissions review;
- signing verification;
- obfuscation/symbol retention where used;
- offline migration/upgrade test from supported versions;
- clean install and upgrade;
- internal/beta acceptance;
- staged rollout/monitor plan;
- rollback/kill-switch behavior that does not strand offline data.

## 23. Release Orchestration

### 23.1 Normal release

1. Merge PRs to protected `main`.
2. CI builds candidate artifacts and deploys Staging.
3. Run migrations, smoke, integration, security, performance, and UAT.
4. Generate component version/release notes.
5. Create protected release tag.
6. Rebuild only if reproducibility is verified; preferred approach promotes the
   previously built commit artifact by digest.
7. Obtain Production/store approval.
8. Verify backup/PITR, capacity, incidents, and rollback readiness.
9. Deploy by component order.
10. Observe canary/staged rollout.
11. Mark release successful and retain prior artifact.

### 23.2 Component order

For compatible cross-component changes:

1. expand database;
2. deploy backward-compatible Backend;
3. deploy Admin/Website;
4. release Mobile;
5. wait for compatibility window/adoption;
6. contract database/remove old API only in a later release.

### 23.3 Hotfix

- branch from current production commit/tag;
- focused tests plus complete affected security/build gate;
- expedited but non-self production approval;
- Staging/canary still required unless the incident makes it impossible;
- deploy immutable patch artifact;
- merge fix back to `main`;
- incident/post-release review.

Urgency does not permit direct SSH edits, mutable image tags, skipped audit, or
unreviewed database changes.

## 24. Rollback and Forward Recovery

### 24.1 Decision

Rollback when the previous artifact remains schema/config compatible and reduces
risk. Forward-fix when rollback would lose/corrupt data or schema compatibility
is gone.

### 24.2 Application rollback

1. Stop traffic expansion.
2. Record incident/release state.
3. Switch Nginx/LB/static pointer to previous digest.
4. Drain failed version.
5. Verify readiness and smoke.
6. Watch error, latency, database, queue, and business-safe signals.
7. Communicate status.
8. Preserve failed artifact/logs for analysis.

### 24.3 Configuration rollback

Configuration is versioned and promoted with validation. Roll back to the prior
known-good version; secrets remain referenced, not copied into Git. Security
policy cannot be weakened automatically.

### 24.4 Database recovery

- Prefer backward-compatible schema and application rollback.
- Use compensating/forward migration for failed transformation.
- Do not run destructive down migrations automatically.
- PITR is a disaster/data-corruption procedure, not routine application rollback.
- If restore is required, stop writes, define recovery target, preserve evidence,
  restore to new infrastructure, validate, then cut over through incident
  command.

## 25. Observability and Monitoring

### 25.1 Signals

| Layer | Signals |
|---|---|
| Edge/Nginx | availability, TLS, status class, latency, rate/WAF, upstream health |
| Backend | request rate/error/duration, saturation, worker/queue, auth/rate-limit outcomes |
| PostgreSQL | availability, replication lag, connections, locks, slow query, disk/WAL, backup |
| Redis | availability, latency, memory, eviction, replication, persistence |
| Admin/Website | Core Web Vitals, JS errors, failed API/form/consent, deployment version |
| Mobile | crash-free sessions, startup, ANR, API/sync errors, app version, release track |
| Delivery | CI duration/failure, deployment frequency/failure, rollback, lead time |

### 25.2 Initial tools

- Sentry separated by application and environment.
- External uptime monitoring from multiple regions.
- Structured JSON logs centralized with retention/access controls.
- Cloudflare and Nginx operational logs.
- GitHub deployment history/artifact metadata.
- Provider/store health and crash dashboards.

Prometheus and Grafana are future-ready:

- scrape service/node/database/exporter metrics on private networks;
- Alertmanager routing and inhibition;
- dashboards as code;
- long-term retention sized deliberately;
- no high-cardinality tenant/customer labels.

### 25.3 Logging

Logs include timestamp, level, service, environment, version, request/correlation
ID, route template, duration, result, and safe actor/tenant opaque IDs only when
needed. They exclude tokens, passwords, secrets, contact details, notes,
documents, full request bodies, and raw financial payloads.

### 25.4 Alerting

Alerts are actionable and map to runbooks:

- page: production unavailable, data integrity/security, database/backup
  critical, sustained severe error/latency;
- urgent ticket: degraded redundancy, rising queue/lag, certificate/secret
  expiry, restore-test failure;
- routine ticket: dependency updates, capacity trend, non-production issue.

Every alert has owner, severity, threshold, evaluation window, runbook,
deduplication, and test schedule.

### 25.5 Service objectives

Initial production objectives pending business approval:

| Capability | Target |
|---|---|
| API availability | 99.9% monthly, excluding approved maintenance |
| Public Website availability | 99.9% monthly |
| Admin availability | 99.5% monthly |
| Database RPO | ≤ 5 minutes |
| Database RTO | ≤ 60 minutes |
| Website/Admin static rollback | ≤ 15 minutes |
| Backend application rollback | ≤ 15 minutes when schema compatible |

These are engineering targets, not public SLAs. Error budgets guide release
risk; they do not justify ignoring security patches.

## 26. Backup Architecture

### 26.1 PostgreSQL

Production combines:

- continuous WAL archiving for PITR;
- regular full base backups using supported PostgreSQL/provider mechanism;
- optional incremental base backups only after operational maturity;
- daily logical dump for selective recovery/portability, not as the only backup;
- checksums/manifests;
- encryption in transit and at rest;
- separate backup identity;
- cross-account/project and preferably cross-region copy;
- immutable/object-lock retention where available.

Copying a live Docker volume is not a valid database backup strategy.

### 26.2 Other data

- customer documents/exports: versioned encrypted object storage and retention.
- Redis: treated as rebuildable cache/coordination unless a feature explicitly
  promotes data to durable; AOF/replication does not replace PostgreSQL backup.
- configuration/IaC: Git plus protected state/versioning.
- secret manager: provider backup/recovery and break-glass access.
- container/static artifacts: registry/object version history.
- mobile offline data: sync/recovery architecture; server backup does not
  remotely recover unsynced lost-device data.

### 26.3 Retention baseline

Subject to privacy/legal/cost review:

- continuous WAL sufficient for 35-day PITR;
- daily base/logical backup for 35 days;
- weekly backup for 12 weeks;
- monthly backup for 12 months;
- release artifacts for supported releases plus incident/legal needs.

Deletion/retention policy applies to backups with documented delayed-erasure
behavior.

### 26.4 Verification

- Every job verifies completion, size sanity, checksum/manifest, encryption, and
  expected WAL continuity.
- Daily automated restore of a recent backup into isolated infrastructure when
  feasible.
- Weekly logical/schema consistency checks.
- Quarterly full timed restore/PITR drill.
- Annual regional/provider disaster exercise.
- Restore evidence records source, target, recovery point, duration, validation,
  issues, and owner.

A backup is not trusted until restoration is demonstrated.

## 27. Disaster Recovery Plan

### 27.1 Roles

- Incident Commander: decisions, severity, timeline.
- Operations Lead: infrastructure recovery.
- Database Lead: restore/PITR/data validation.
- Security Lead: compromise assessment/credential rotation/evidence.
- Application Leads: compatibility and smoke.
- Communications Lead: internal/customer/status communication.
- Scribe: immutable timeline and actions.

### 27.2 Recovery sequence

1. Detect and declare incident.
2. Stop unsafe deploys/writes; preserve logs and evidence.
3. Classify outage, corruption, compromise, and blast radius.
4. Choose failover, application rollback, forward repair, or restore.
5. Establish recovery infrastructure from known-good IaC/config.
6. Restore secrets/identity through break-glass.
7. Restore PostgreSQL base backup and WAL to target.
8. Validate manifests, schema, row/business invariants, tenant isolation, audit
   continuity, object references, and application compatibility.
9. Restore/rebuild Redis and application artifacts.
10. Deploy exact compatible artifacts.
11. Smoke privately.
12. Shift DNS/load balancer traffic.
13. Monitor and reconcile queued/mobile sync behavior.
14. Communicate recovery and known limitations.
15. Preserve evidence, rotate compromised credentials, and conduct review.

### 27.3 Scenario playbooks

| Scenario | Primary response |
|---|---|
| One API origin fails | Remove origin, replace from immutable artifact, restore redundancy |
| Region/origin network fails | Fail Cloudflare/LB to healthy origin/region |
| Bad backend release | Blue/green rollback by digest |
| Bad migration | Stop rollout; app rollback if compatible, otherwise forward repair |
| Accidental data deletion | Stop writes as needed; PITR to isolated cluster; validate/cut over or selectively reconcile |
| Database corruption | Isolate primary; restore/failover with integrity validation |
| Redis loss | Failover/rebuild; verify rate/session/cache implications |
| Secret compromise | Revoke/rotate, redeploy, invalidate sessions where needed, investigate |
| Registry/GitHub outage | Use trusted replicated artifacts and documented manual promotion |
| Cloudflare/DNS compromise | Lock account, rotate API/tokens, restore reviewed DNS/config, validate certificates |
| Mobile bad release | Halt staged rollout, feature containment, higher-version fix |

### 27.4 DR safeguards

- Recovery never overwrites the only evidence/source.
- Restores occur to new targets before cutover.
- DNS TTL/failover is planned before incident.
- Break-glass accounts are hardware-MFA protected, monitored, and tested.
- Runbooks are accessible during GitHub/provider outages.
- Manual commands are peer-reviewed/live-logged when time permits.

## 28. Security and Supply Chain

### 28.1 Scanning

- Dependabot/Renovate for language, action, container, and future Terraform
  dependencies.
- Dependency review on PR lockfile changes.
- CodeQL/SAST for supported languages.
- Ruff/Bandit-equivalent Python security lint through approved configuration.
- secret scanning plus push protection/custom patterns.
- Dockerfile/Compose/IaC scanning.
- OCI vulnerability scan before release and continuous registry rescan.
- mobile dependency/manifest/permission checks.
- DAST against Staging with safe accounts/data.
- scheduled full scans to detect newly disclosed vulnerabilities.

### 28.2 Artifact trust

- Reproducible/locked dependencies.
- Full-SHA pinned build actions.
- Isolated hosted/ephemeral runners.
- SBOM for OCI and release packages.
- build provenance/attestation bound to artifact digest.
- checksums and release metadata.
- image/package signing roadmap with keyless OIDC where supported.
- production verifies digest and, in the roadmap, signature/attestation policy.

### 28.3 Vulnerability policy

Severity is combined with exploitability, exposure, asset/data sensitivity, and
available fix:

- exploitable critical in Internet-facing/runtime path: block release and urgent
  response;
- high runtime: block unless approved time-limited exception;
- medium/low: tracked remediation SLA;
- false positives: evidence, owner, expiry, periodic re-evaluation.

## 29. Infrastructure as Code Roadmap

### Phase 0 — Documented Docker Compose baseline

- repeatable local stack;
- Staging on isolated Ubuntu;
- manual-reviewed production pilot only if risk accepted;
- backup, monitoring, TLS, firewall, deployment scripts documented;
- no claim of HA from one host.

### Phase 1 — Hardened multi-origin production

- two Ubuntu application origins;
- external load/health routing;
- managed or replicated PostgreSQL/Redis;
- GHCR digest promotion;
- Cloudflare WAF/CDN/Full strict/AOP;
- centralized logs/Sentry/uptime;
- automatic blue/green and rollback;
- encrypted PITR backup.

### Phase 2 — Terraform foundation

```text
infra/
├── modules/
│   ├── network/
│   ├── compute/
│   ├── postgres/
│   ├── redis/
│   ├── object-storage/
│   ├── dns-cloudflare/
│   ├── monitoring/
│   └── identity/
└── environments/
    ├── staging/
    └── production/
```

- remote encrypted versioned state with locking;
- separate state/account/project per environment;
- OIDC plan/apply roles;
- PR plan with policy/security scan;
- protected apply after approval;
- no secrets in plan/state where avoidable;
- drift detection;
- module/version/ownership policy;
- break-glass import/recovery runbook.

### Phase 3 — Managed orchestration and regional resilience

- evaluate managed containers/Kubernetes only when scale/availability/operations
  justify complexity;
- autoscaling and disruption budgets;
- policy-based admission/signature verification;
- multi-region read/standby strategy;
- automated failover tested against RPO/RTO;
- Prometheus/Grafana and SLO automation.

Terraform readiness does not mean copying manual resources into code without
design. The provider, state backend, network, identity, and managed-service
choices require ADRs.

## 30. Deployment Access and Change Management

- Production SSH is disabled by default; deployment uses automation.
- Emergency access uses named short-lived identity, hardware MFA, reason,
  approval, session logging, and post-use review.
- No shared root accounts.
- `sudo` is least privilege and logged.
- Host patches use tested maintenance cadence and image replacement preference.
- Deployment records include actor, approver, component, version/digest,
  migration, environment, start/end, outcome, and rollback.
- Maintenance/status communication is tied to severity/runbook.
- Manual console changes are reconciled into IaC/config or reverted immediately.

## 31. DevOps Metrics

Track per component:

- deployment frequency;
- lead time for changes;
- change failure rate;
- time to restore;
- CI queue/duration/flakiness;
- build reproducibility/cache effectiveness;
- vulnerability age;
- backup/restore success and achieved RPO/RTO;
- environment drift;
- mobile rollout health/adoption;
- percentage of deployments promoted by digest with provenance.

Metrics improve the system; they are not used to pressure individuals or bypass
quality.

## 32. Runbook Catalog

Required runbooks:

- backend blue/green deploy/rollback;
- Admin/Website atomic deploy/rollback;
- mobile staged release/halt;
- migration preflight/failure/forward repair;
- PostgreSQL backup/PITR/full restore;
- origin/database/Redis failover;
- secret/signing/certificate rotation;
- GitHub/registry/Cloudflare outage;
- high error/latency/saturation;
- disk/WAL/replication lag;
- security alert/credential compromise;
- form/CRM delivery failure;
- customer-facing incident/status communication.

Each runbook has owner, prerequisites, safe commands/automation link, validation,
rollback, escalation, and last drill date.

## 33. DevOps Checklists

### 33.1 Repository

- [ ] `main`, release refs, tags, and environments are protected.
- [ ] CODEOWNERS covers application, workflow, infrastructure, migration, and
      security paths.
- [ ] `ci/gate` always runs and path detection covers shared changes.
- [ ] Actions are allowlisted and pinned to full commit SHAs.
- [ ] Secret scanning/push protection/dependency review/CodeQL are enabled as
      licensing permits.
- [ ] Lockfiles and toolchain versions are committed.
- [ ] Merge/tag/version/release-note policy is automated.

### 33.2 CI

- [ ] Format, lint, type, unit, integration, build, and security gates run for
      every affected component.
- [ ] Untrusted PRs have read-only permissions and no secrets.
- [ ] Caches/artifacts contain no secrets and have retention.
- [ ] Flaky tests are owned, quarantined only with expiry, and cannot hide
      critical coverage.
- [ ] Contract, generated-code, migration, and design-token drift checks exist.

### 33.3 Artifact and release

- [ ] Artifact is immutable, checksummed, identified by commit/version/digest.
- [ ] SBOM/provenance exists and vulnerability policy passes.
- [ ] Same artifact passed Staging/UAT.
- [ ] Compatibility, migration, observability, capacity, and rollback are ready.
- [ ] Production/mobile approval prevents self-approval.
- [ ] Release deployment and outcome are recorded.

### 33.4 Infrastructure

- [ ] Production has no unsupported single point for claimed HA.
- [ ] Database/Redis are private; application origins are restricted.
- [ ] Cloudflare uses Full strict, WAF, safe cache rules, and origin protection.
- [ ] Containers are non-root, limited, scanned, and gracefully stopped.
- [ ] Nginx/trusted proxy/headers/timeouts/limits are tested.
- [ ] Hosts/runtime/dependencies/certificates are patched and monitored.

### 33.5 Secrets

- [ ] Per-environment inventory, owner, scope, rotation, and expiry exist.
- [ ] OIDC replaces long-lived cloud credentials where possible.
- [ ] Runtime secrets use a managed secret store.
- [ ] Signing/production secrets are accessible only after environment approval.
- [ ] Rotation and compromise response have been tested.
- [ ] Logs, errors, caches, build args, images, SBOMs, and artifacts contain no
      secrets.

### 33.6 Monitoring and recovery

- [ ] Liveness, readiness, smoke, uptime, Sentry, logs, and core metrics work.
- [ ] Alerts are actionable, routed, tested, and linked to runbooks.
- [ ] PostgreSQL WAL/base/logical backups are encrypted and independently stored.
- [ ] Backup integrity and WAL continuity are monitored.
- [ ] Recent restore meets RPO/RTO and is evidenced.
- [ ] Quarterly DR and mobile rollback exercises are scheduled.

## 34. Implementation Sequence

1. Protect repository, define CODEOWNERS/rulesets/environments.
2. Add path detection, common gate, and documentation policy.
3. Implement Mobile and Backend PR CI using current local commands.
4. Add backend integration/migration/OpenAPI/image tests.
5. Enable dependency, secret, SAST, container, SBOM/provenance gates.
6. Establish registry and immutable release metadata.
7. Build isolated Staging with automated deploy/smoke.
8. Implement PostgreSQL PITR, restore verification, logs/Sentry/uptime.
9. Implement production multi-origin blue/green and approvals.
10. Implement Android internal/beta/production release.
11. Activate Admin/Website CI/CD only when their implementations exist.
12. Introduce Terraform with OIDC/state/policy/drift.
13. Add Prometheus/Grafana and regional resilience when justified.

Each step has acceptance tests and rollback. Tool installation alone is not
completion.

## 35. Decisions Requiring ADR

- Hosting/cloud provider, regions, and managed versus self-hosted PostgreSQL/
  Redis.
- Container registry and static artifact/object store.
- Node package manager and Python lock tooling.
- GitHub plan/features for environments, code security, and private repository.
- Blue/green load balancing implementation and Cloudflare plan.
- Runtime secret manager and OIDC claim policy.
- Mobile signing and store automation.
- Admin SSR versus static deployment.
- Website form/edge runtime.
- Backup provider, encryption, retention, and cross-region design.
- Sentry/log/metrics vendors and data residency.
- Terraform state backend, accounts/projects, modules, and apply workflow.
- Production SLO/RPO/RTO and public SLA.
- Artifact signing/admission enforcement.

## 36. External Standards and Operational References

- [GitHub Actions security](https://docs.github.com/en/actions/how-tos/secure-your-work)
  governs token permissions, OIDC, secure automation, and artifact attestations.
- [GitHub deployments and environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments)
  governs environment secrets, reviewers, branches/tags, and protection rules.
- [GitHub secure use](https://docs.github.com/en/actions/reference/security/secure-use)
  governs full-SHA pinning and workflow hardening.
- [Docker build attestations](https://docs.docker.com/build/ci/github-actions/attestations/)
  and [SBOM attestations](https://docs.docker.com/build/metadata/attestations/sbom/)
  guide OCI provenance/SBOM implementation.
- [PostgreSQL continuous archiving and PITR](https://www.postgresql.org/docs/current/continuous-archiving.html)
  and [pg_basebackup](https://www.postgresql.org/docs/current/app-pgbasebackup.html)
  govern database backup/recovery mechanics for the deployed major version.
- [Cloudflare Authenticated Origin Pulls](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/explanation/)
  informs origin authentication; account-specific certificates and origin
  firewalling remain required design decisions.
- [Semantic Versioning](https://semver.org/) defines component version meaning.
- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
  governs the future IaC implementation after the provider/state ADR.

External documentation must be rechecked when workflows/infrastructure are
implemented or upgraded. It does not override Vasool OS security, tenant,
financial-integrity, privacy, or offline-first requirements.
