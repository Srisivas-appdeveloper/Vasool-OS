# Vasool OS Security Architecture

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Security baseline ready for architecture review |
| Last updated | 2026-07-24 |
| Owner | Vasool OS Security and Engineering |
| Classification | Internal |
| API contract | `docs/05_API_SPECIFICATION.md` |
| Database contract | `docs/04_DATABASE_DESIGN.md` |
| Review cycle | Quarterly and after every material architecture change |

This document is the official security standard for Vasool OS. It defines
mandatory security outcomes, trust boundaries, responsibilities, and release
gates. It does not claim regulatory certification and does not replace legal,
privacy, or independent security review.

Vasool OS manages recurring collections; it is not lending software. Security
controls must not expand the product into credit scoring, underwriting,
interest calculation, collateral management, or loan origination.

## 1. Security Objectives

Vasool OS must preserve:

- **Confidentiality:** a business, employee, or attacker cannot read another
  business's customers, collections, reports, settings, documents, or secrets.
- **Integrity:** committed collection facts cannot disappear or be silently
  rewritten; corrections are attributable Adjustments.
- **Availability:** field collection continues safely during network loss and
  recovers without duplicated financial facts.
- **Authenticity:** sensitive actions can be tied to a user, session, trusted
  device, business, request, and time.
- **Accountability:** privileged, financial, deletion, authentication, and
  security actions leave tamper-evident audit evidence.
- **Privacy:** only necessary personal data is collected, exposed, retained,
  synchronized, logged, and exported.

Security is a product requirement. Controls that materially affect the
offline-first workflow require product, architecture, and security approval;
they may not be silently disabled to improve convenience.

## 2. Governing Standards

The baseline is aligned to:

- [OWASP Mobile Top 10 2024](https://owasp.org/www-project-mobile-top-10/);
- [OWASP Mobile Application Security Verification Standard](https://mas.owasp.org/MASVS/)
  and MASTG testing guidance;
- [OWASP API Security Top 10 2023](https://owasp.org/API-Security/editions/2023/en/0x03-introduction/);
- [NIST SP 800-61 Revision 3](https://csrc.nist.gov/pubs/sp/800/61/r3/final)
  for incident-response integration;
- current Android and Apple platform security guidance, including
  [Android Keystore](https://developer.android.com/privacy-and-security/keystore)
  and [Apple Keychain Services](https://developer.apple.com/documentation/security/keychain-services).

The OWASP lists are awareness baselines, not exhaustive assurance standards.
Vasool OS also requires threat modeling, code review, dependency controls,
cloud configuration review, penetration testing, and operational monitoring.

## 3. Scope and Assets

### Protected assets

| Asset | Classification | Security requirement |
|---|---|---|
| Passwords, refresh tokens, signing and encryption keys | Restricted | Never logged or synchronized; non-reversible token/password storage; managed key custody. |
| Customer contact, address, notes, documents | Confidential personal data | Tenant and assignment authorization; encryption; minimum display/export. |
| Collections, Adjustments, occurrences, expenses | Confidential financial records | Immutable facts, authenticated writes, idempotency, audit, reconciliation. |
| Business, branch, employee, role and settings data | Confidential business data | Tenant isolation, RBAC, change audit. |
| Mobile offline database and sync queue | Restricted local data | Authenticated encryption, device-bound keys, offline expiry, tamper detection. |
| Audit and security telemetry | Restricted security data | Append-only controls, limited access, integrity, defined retention. |
| Backups and exports | Restricted bulk data | Encryption, short-lived access, immutable copies, restore testing. |
| Source, build pipeline, signing identities | Restricted engineering data | Least privilege, protected branches, signed/reproducible release controls. |

### Threat actors

- unauthenticated internet attackers and automated credential-stuffing bots;
- malicious or over-privileged users within a legitimate business;
- one tenant attempting to access another tenant;
- a person holding a lost or stolen unlocked phone;
- malware, rooted/jailbroken devices, runtime instrumentation, and repackaged
  applications;
- compromised packages, build runners, registries, or third-party services;
- malicious or careless operators, developers, and support personnel;
- attackers holding leaked cloud, database, backup, or CI credentials;
- denial-of-service actors and opportunistic scanners.

The mobile application and every client-supplied identifier, timestamp, role,
device status, attestation result, and sync payload are untrusted input.

## 4. Security Architecture

```mermaid
flowchart LR
    subgraph D["Untrusted / Partially Trusted Device"]
        UI["Flutter UI\nleast data display"]
        SS["Secure Storage\nrefresh token + key handles"]
        LDB["Encrypted Local Database\ncustomers + collections"]
        SQ["Protected Sync Queue\nmutation IDs + versions"]
        DI["Device Integrity Signals\nattestation + root/jailbreak"]
        UI --> LDB
        UI --> SQ
        SS --> LDB
        DI --> UI
    end

    subgraph E["Public Edge Trust Boundary"]
        DNS["Protected DNS"]
        EDGE["CDN / DDoS / WAF"]
        TLS["Nginx / Load Balancer\nTLS 1.3 + HSTS"]
        DNS --> EDGE --> TLS
    end

    subgraph A["Private Application Boundary"]
        API["FastAPI\nschema validation"]
        AUTH["Authentication + Session Service"]
        AZ["RBAC + Tenant + Assignment Authorization"]
        SYNC["Idempotency + Sync Service"]
        WORK["Background Workers"]
        API --> AUTH
        API --> AZ
        API --> SYNC
        SYNC --> WORK
    end

    subgraph DATA["Restricted Data Boundary"]
        PG["PostgreSQL\nRLS + encrypted storage"]
        REDIS["Redis\nrate/session cache only"]
        OBJ["Private Object Storage\ncustomer docs + exports"]
        BK["Encrypted Immutable Backups\nPITR + cross-account copy"]
    end

    subgraph SEC["Security Control Plane"]
        KMS["KMS / HSM"]
        SM["Secrets Manager"]
        SIEM["Central Audit / SIEM"]
        ALERT["Alerting + Incident Response"]
        KMS --> SM
        SIEM --> ALERT
    end

    D -- "HTTPS + pin validation\nJWT + tenant + device" --> E
    TLS --> API
    AUTH --> PG
    AZ --> PG
    SYNC --> PG
    WORK --> PG
    WORK --> OBJ
    API --> REDIS
    PG --> BK
    OBJ --> BK
    SM --> API
    SM --> WORK
    KMS --> PG
    KMS --> OBJ
    API --> SIEM
    PG --> SIEM
    EDGE --> SIEM
```

### Trust boundaries

1. **Device boundary:** storage is exposed if the OS, application process, or
   screen is compromised. Platform controls reduce risk but do not make the
   client trusted.
2. **Internet boundary:** all traffic is hostile until TLS, request limits,
   authentication, validation, tenant context, and authorization succeed.
3. **Application boundary:** application services receive least-privilege
   identities and cannot bypass database isolation during normal operation.
4. **Data boundary:** database, object store, backups, and audit systems are
   private, encrypted, separately credentialed, and not internet addressable.
5. **Control-plane boundary:** cloud administration, KMS, secrets, CI/CD, and
   security monitoring require stronger identity controls than application use.

## 5. Threat Model

The project uses STRIDE per trust boundary and records threats in architecture
reviews. Abuse cases for tenant crossing, financial manipulation, offline
replay, account takeover, and bulk export are mandatory.

| ID | Threat | STRIDE | Initial risk | Mandatory controls | Residual risk |
|---|---|---|---|---|---|
| T01 | Credential stuffing takes over collector/owner account | Spoofing | Critical | Rate limits, breached-password rejection, MFA for privileged roles, login anomaly alerts, session/device review | Medium |
| T02 | Stolen refresh token creates sessions | Spoofing | Critical | Opaque hashed tokens, rotation, family reuse detection, device/session binding, short idle/absolute expiry | Low |
| T03 | Tenant UUID manipulation exposes another business | Information disclosure | Critical | Membership check, object/function/property authorization, composite tenant FKs, forced PostgreSQL RLS, cross-tenant tests | Low |
| T04 | Collector changes amount/customer on a committed receipt | Tampering | Critical | Immutable Collection fields, explicit Adjustment/void workflow, approval, audit, reconciliation | Low |
| T05 | Offline retry creates duplicate money records | Tampering | Critical | Client mutation UUID, HTTP idempotency key, unique database constraints, replayed result, transactional sync | Low |
| T06 | Lost unlocked phone exposes offline customers | Information disclosure | High | Encrypted DB, hardware-backed key wrapper, local lock, offline expiry, remote session/device revoke, selective display | Medium |
| T07 | Rooted device extracts data or instruments app | Tampering/disclosure | High | Integrity signals, hardware keys, obfuscation, runtime defenses, risk-based restrictions, rapid revocation | Medium |
| T08 | MITM intercepts API traffic | Spoofing/disclosure | Critical | TLS 1.3, hostname validation, HSTS, SPKI pins with backup, secure time and pin rotation | Low |
| T09 | Malicious insider exports a tenant's customer base | Disclosure | Critical | Least privilege, owner-approved export role, step-up authentication, quotas, watermarking, audit and alerts | Medium |
| T10 | Compromised dependency/build injects malware | Tampering | Critical | Lockfiles, provenance, reviews, dependency/SBOM scanning, isolated CI, protected signing keys, store verification | Medium |
| T11 | API request exhausts database/worker resources | Denial of service | High | Edge limits, per-user/business/device quotas, bounded pagination/batches, timeouts, circuit breakers | Medium |
| T12 | SSRF reaches cloud metadata or control plane | Elevation/disclosure | Critical | No arbitrary URLs, egress deny-by-default, destination allowlists, metadata blocking, response limits | Low |
| T13 | Backup or export link leaks bulk records | Disclosure | Critical | KMS encryption, private buckets, short signed URLs, no public ACLs, object lock, access alerts | Low |
| T14 | Operator changes production without evidence | Repudiation/tampering | High | SSO MFA, JIT roles, approval, immutable cloud/database audit, no shared accounts | Low |
| T15 | Audit records are altered after fraud | Repudiation | Critical | Append-only DB protections, external log sink, restricted maintenance, integrity checks, immutable retention | Low |
| T16 | Sync conflict silently overwrites newer data | Tampering | High | Version checks, typed conflict policy, no universal last-write-wins, explicit audited resolution | Low |
| T17 | Sensitive data leaks through logs, clipboard, screenshots, or notifications | Disclosure | High | Redaction, clipboard prohibition, sensitive-screen protection, generic notifications, privacy tests | Medium |
| T18 | Ransomware or regional outage destroys primary data | Denial/tampering | Critical | PITR, immutable cross-account backups, tested restore, documented RPO/RTO and regional recovery | Medium |

Risk owners must accept residual High or Critical risks in writing before
release. Acceptance has an expiry date, compensating controls, and remediation
owner.

## 6. Authentication Architecture

### Password authentication

- Passwords are transmitted only over TLS and never stored or logged in
  plaintext.
- The production password construction is `bcrypt-sha256` with a calibrated
  bcrypt work factor of at least 12, unique salt, and stored algorithm/version.
  The SHA-256 pre-hash prevents raw bcrypt's 72-byte truncation behavior.
- Work factor is benchmarked annually and increased through login-time rehash.
- Minimum password length is 12 characters; long passphrases are supported.
  Composition rules are not used beyond rejecting common/breached values and
  control characters.
- Password reset tokens contain at least 128 bits of entropy, are stored
  hashed, expire within 15 minutes, and are single use.
- Forgot-password responses and approximate timing do not reveal whether an
  account exists.
- Password change and recovery revoke other refresh-token families by default
  and create high-signal audit events.

An ADR may migrate new hashes to Argon2id. Existing hashes are upgraded only
after successful authentication; password material is never decrypted.

### Privileged multi-factor authentication

- Super Admin and Business Owner accounts require phishing-resistant MFA before
  production access. Passkeys/WebAuthn are preferred; TOTP is the controlled
  fallback.
- Manager and Accountant roles require step-up authentication for exports,
  role changes, voids/adjustments above policy limits, and security settings.
- Recovery codes are one-time, hashed, rate limited, and shown once.
- SMS is not an accepted privileged second factor.

### Access tokens

- Access JWT lifetime is 15 minutes.
- Production signing uses an asymmetric KMS/HSM-held key: ES256 or EdDSA after
  compatibility validation. Symmetric HS256 is restricted to isolated local
  development.
- The verifier allowlists algorithm, issuer, audience, key ID, and clock skew;
  token headers never select arbitrary algorithms or keys.
- Claims include `sub`, `sid`, `jti`, `iss`, `aud`, `iat`, `nbf`, `exp`,
  `device_id`, and an authorization/membership version. PII, full roles,
  passwords, and secrets are excluded.
- Signing keys rotate at least every 90 days and immediately on suspected
  compromise. Old public keys remain available only through the maximum valid
  access-token window.
- Authorization is still resolved server-side; a valid token does not prove
  current tenant membership or permission.

### Refresh-token rotation and revocation

- Refresh tokens are opaque values generated from at least 256 random bits.
- The server stores only a keyed hash plus token-family, session, device,
  creation, expiry, rotation, replacement, and revocation metadata.
- Refresh lifetime is 30 days absolute; inactivity timeout is 7 days.
- Every successful refresh atomically consumes the old token and issues a new
  token in the same family.
- Reuse of a consumed token revokes the family and session, raises a security
  alert, and requires full authentication.
- Refresh tokens are returned only in login/refresh responses and stored only
  in platform secure storage.

### Multiple-device sessions and device trust

- Each device has an independent session. Users can view device label,
  platform, app version, approximate last activity, and revoke any session.
- Default session absolute lifetime is 30 days, idle lifetime 7 days, subject
  to shorter privileged-role policies.
- “Logout all devices” revokes all token families and increments the user's
  session/security version.
- Device registration records an app-generated installation UUID, platform,
  integrity signals, app version, notification token ciphertext, first/last
  seen, and trust state.
- `trusted` is not permanent. Trust is recalculated from authentication
  strength, device integrity, app version, recent risk, and administrative
  action.
- Device states are `pending`, `trusted`, `limited`, `blocked`, or `retired`.
  Root/jailbreak alone is a risk signal; it is not treated as infallible proof.
- High-risk or new-device login prompts step-up authentication and alerts the
  account owner.

## 7. Authorization Architecture

Authorization is deny-by-default and evaluated in this order:

1. valid user, session, device state, and token;
2. active membership in `X-Business-ID`;
3. role permission for the operation;
4. branch, Assignment, ownership, and data-scope rules;
5. property-level rules for requested/returned fields;
6. current entity state and separation-of-duties rules.

Changing an HTTP method, UUID, nested foreign key, query filter, body field, or
sync payload must not bypass authorization. Database RLS is defense in depth,
not the only authorization layer.

### Canonical roles

- **Super Admin:** platform-control-plane role, not a normal tenant role.
  Cross-tenant customer/collection access is denied by default. Time-bounded
  break-glass access requires ticket, reason, MFA, approval, and enhanced audit.
- **Business Owner:** highest tenant authority, including workforce, settings,
  reports, exports, security policy, and device/session review.
- **Manager:** branch/business operations and supervised corrections, excluding
  ownership transfer and platform security.
- **Field Collector:** assigned customer worklist, collection creation, missed
  events, and minimal customer profile access.
- **Accountant:** financial history, expenses, reconciliation, reports, and
  approved exports; no workforce/security administration.
- **Viewer:** read-only, explicitly scoped business views with no exports by
  default.

### RBAC permission matrix

Legend: `A` all tenant scope, `B` assigned branch/scope, `S` assigned customers,
`R` read-only, `P` policy/approval required, `—` denied.

| Capability | Super Admin | Owner | Manager | Collector | Accountant | Viewer |
|---|---:|---:|---:|---:|---:|---:|
| Platform configuration/tenant lifecycle | A | — | — | — | — | — |
| View tenant security metadata | P | A | B | own | R | — |
| Manage business profile/branches | — | A | B | — | — | R |
| Manage roles and employees | P | A | B | — | — | — |
| Assign customers to collectors | — | A | B | — | — | R |
| Create/update customers | — | A | B | S | — | — |
| Soft-delete customers | — | A | P | — | — | — |
| Read customer profiles | P | A | B | S | B | B/R |
| Read customer documents/notes | P | A | B | S/minimum | P | — |
| Create Collections | — | A | B | S | — | — |
| Update collection metadata | — | A | B | own/recent | — | — |
| Void or approve Adjustment | P | A | P | — | P | — |
| Read collection history | P | A | B | S | A | B/R |
| Manage expenses | — | A | B | own/create | A | R |
| View dashboards/reports | P | A | B | S | A | B/R |
| Export reports/customer data | P | A/P | P | — | P | — |
| Manage business settings | — | A | limited | own settings | own settings | own settings |
| Review/revoke devices and sessions | P | A | B | own | own | own |
| Resolve non-financial sync conflicts | P | A | B | own/S | B | — |
| Access audit logs | P | A | B/limited | own actions | financial | — |

No role can approve its own privileged Adjustment, ownership change, or
break-glass request when separation of duties is required. Permission codes in
the API specification remain the enforcement contract; roles are configurable
bundles subject to these maximum boundaries.

## 8. Flutter Mobile Security

The mobile application is a data cache and command origin, not an authorization
authority. Server controls are mandatory even if the Flutter UI hides an
action.

### Local key hierarchy

```mermaid
flowchart TD
    RNG["OS Cryptographic RNG"] --> MK["Random 256-bit Database Master Key"]
    AK["Android Keystore / StrongBox when available"] --> WK["Non-exportable Wrapping Key"]
    IK["iOS Keychain / Secure Enclave-backed access control"] --> WK
    WK --> EKM["Wrapped Database Master Key"]
    MK --> EKM
    EKM --> DB["Authenticated Encrypted Local Database"]
    WK --> TOK["Secure Storage\nrefresh token + device key handle"]
    DB --> QUEUE["Encrypted Sync Queue"]
```

- A fresh 256-bit database master key is generated with the OS cryptographic
  random source per installation.
- The key is wrapped by a non-exportable platform key. Android uses Keystore
  with hardware-backed/StrongBox protection when available. iOS uses a
  non-synchronizing, this-device-only Keychain protection class; private signing
  keys use Secure Enclave when supported.
- Secure Storage holds only small secrets and key handles: refresh token,
  wrapped database key, device-registration key handle, and local-lock state.
  Customer and collection records do not belong in key-value secure storage.
- Backup/restore does not migrate device-bound wrapping keys. Sensitive app
  data, secure preferences, databases, and queue files are excluded from cloud
  and device backups.
- Logout destroys refresh credentials and local unlock state. “Remove local
  data” additionally destroys the wrapped master key before deleting files.
- Cryptographic failures fail closed and preserve recoverable pending writes
  until an explicit, audited recovery decision.

### Encrypted local database

- The chosen Hive/Isar storage design must provide authenticated encryption for
  sensitive records and indexes. If the selected engine cannot meet this
  outcome, it must be wrapped with reviewed record encryption or replaced
  through an ADR; “private app directory” is not encryption.
- Use an approved AEAD construction such as AES-256-GCM with a unique nonce per
  encryption and authenticated record identity/schema version.
- Search indexes, thumbnails, cached API bodies, temporary files, and
  background-worker data receive the same protection or contain no sensitive
  values.
- Database files are not shared through intents, document providers, app
  groups, or debug backup mechanisms.
- Decrypted values live in memory only as long as required. Large customer
  lists are paged and cleared when the session locks.
- Migration code must handle key rotation atomically and retain a rollback-safe
  encrypted copy until validation succeeds.

### Token and biometric handling

- Access tokens remain in memory and are not written to disk.
- Refresh tokens are Keychain/Keystore-backed through Flutter Secure Storage
  configured with the platform's strongest compatible protection.
- Biometrics unlock a device-held key or local session; biometric success is
  not sent as proof of server identity and never replaces the account
  credential/MFA recovery path.
- Biometric enrollment changes invalidate biometric-bound local unlock where
  supported.
- Background tasks cannot obtain sensitive keys after the local session is
  locked unless the explicitly approved sync policy allows it.

### Network and certificate pinning

- Native hostname verification and the platform trust store remain enabled.
- Release builds add SPKI public-key pins for first-party API hosts. At least
  one active and one offline backup pin ship in the app.
- Pin rotation overlaps old/new keys for at least one supported app-release
  cycle and is rehearsed before certificate renewal.
- Pin failure is fail closed for authentication, sync, and financial writes.
  There is no user-clickable bypass.
- Emergency pin recovery uses a separately signed, expiry-bounded configuration
  accepted only through an already trusted path, or a forced app update.
  General remote configuration cannot disable TLS verification.
- Proxy debugging and custom trust roots are permitted only in clearly marked
  non-production builds that cannot be store-signed.

### Root, jailbreak, integrity, and tamper signals

- Android integrates Play Integrity; iOS integrates App Attest/DeviceCheck
  where supported. Results are verified by the backend with nonce, package/bundle
  identity, signing certificate/team, freshness, and replay protection.
- Root/jailbreak, debugger, hooking, emulator, altered signature, unexpected
  installer, and integrity failures feed a risk engine.
- These signals are bypassable and never grant access. They can restrict bulk
  export, privileged roles, background sync, or offline duration; high-confidence
  tampering blocks financial writes and prompts re-authentication.
- Release builds are obfuscated, strip debug symbols from distributed
  binaries, disable debug services, and retain protected symbols in the crash
  service.
- The server rejects known-vulnerable and unsupported app versions according
  to a signed minimum-version policy.

### Platform interaction and privacy

- No passwords, tokens, full contact values, collection amounts, or document
  contents are copied automatically to the clipboard. Explicit low-risk copies
  are labeled and cleared after a short interval where the OS permits.
- Sensitive account, document, export, and recovery screens use Android
  `FLAG_SECURE` or equivalent protection. iOS obscures sensitive UI in the app
  switcher and reacts to screen-capture state. Controls reduce exposure but
  cannot prevent external-camera capture.
- Push notifications contain generic text and opaque routing identifiers, not
  customer names, phone numbers, balances, or collection amounts.
- Deep links are allowlisted, use verified universal/app links, validate every
  parameter, and require in-app authorization after opening.
- Camera, files, contacts, and location permissions are requested just in time,
  explained, minimized, and remain optional unless a documented feature
  requires them.
- Screens and analytics events never expose raw personal data to third-party
  analytics or crash services.
- Release builds contain no test endpoints, sample credentials, administrative
  menus, or environment secrets.

### Mobile logging

- Production logging defaults to metadata only: event code, request ID, timing,
  app version, and coarse failure category.
- Redact tokens, headers, password fields, customer names/contacts/addresses,
  notes, document keys, collection payloads, device identifiers, and database
  keys.
- Logs have bounded retention and are not readable by other applications.
- Crash attachments and screenshots require explicit filtering before upload.

## 9. API and Backend Security

### Transport and edge

- Production accepts TLS 1.3 with approved AEAD cipher suites. TLS 1.2 may be
  enabled only through a documented compatibility exception with forward-secret
  modern cipher suites; older protocols and insecure renegotiation are disabled.
- Certificates use automated issuance/renewal, monitored expiry, protected
  private keys, and Certificate Transparency monitoring where applicable.
- HTTP redirects to HTTPS only at the public edge; authenticated APIs are not
  served over cleartext.
- HSTS uses at least `max-age=31536000; includeSubDomains`; preload is enabled
  only after all subdomains are verified HTTPS-only.
- Edge DDoS controls and WAF rules provide coarse protection. Application
  validation and authorization do not rely on a WAF.

### Request processing order

Every request passes these controls in order:

1. connection/TLS and edge request-size limits;
2. normalized path/host/method allowlist;
3. request ID and safe telemetry context;
4. route-specific rate and resource limits;
5. authentication and session/device checks;
6. tenant membership and PostgreSQL transaction tenant context;
7. schema validation with closed request models;
8. function, object, Assignment, and property authorization;
9. idempotency and optimistic-concurrency checks;
10. domain transaction, audit evidence, and safe response serialization.

Authentication failures do not disclose account, tenant, or resource existence.
Tenant context is never taken from a body field when `X-Business-ID` is the
contract.

### Input and output validation

- FastAPI/Pydantic models reject unknown fields, type coercion that changes
  security meaning, non-canonical UUIDs, out-of-range amounts, malformed dates,
  excessive strings/arrays, and unsupported enum values.
- Financial amounts are fixed two-decimal strings converted to exact decimals;
  floating-point arithmetic is prohibited.
- File uploads stream through size/type/signature checks, malware scanning, and
  randomized object keys. Files are never executed or served inline from the
  API origin.
- Filenames, URLs, templates, queries, redirects, and object keys are treated as
  untrusted. SQL is parameterized through SQLAlchemy; no dynamic string SQL
  accepts client fragments.
- Responses use explicit schemas and property-level authorization. ORM objects
  are not serialized wholesale.
- Errors do not expose stack traces, SQL, internal hosts, paths, dependency
  versions, constraint names, or secrets.

### API abuse controls

- Rate limits use layered keys: IP reputation, user, session, tenant, device,
  endpoint, and sensitive business flow. Limits follow the API specification.
- IP blocking is time bounded and reputation/risk based. Mobile carrier NAT
  addresses are not permanently blocked for one user's behavior.
- Login, password recovery, refresh, report export, bulk search, and sync have
  dedicated stricter limits.
- Pagination, date ranges, sort fields, query cost, sync batches, JSON depth,
  decompressed size, worker time, and export concurrency are bounded.
- Suspicious automation receives progressive delay, step-up authentication,
  session challenge, or temporary block without revealing detection rules.
- Outbound integrations use destination allowlists, DNS/IP revalidation,
  response-size/time limits, and deny access to loopback, private, link-local,
  metadata, and control-plane addresses.

### CORS and security headers

- CORS is disabled unless an approved browser client exists. When enabled, it
  uses exact HTTPS origins, explicit methods/headers, no wildcard with
  credentials, and the shortest practical preflight cache.
- API responses set `X-Content-Type-Options: nosniff`,
  `Referrer-Policy: no-referrer`, a restrictive
  `Permissions-Policy`, and `Cache-Control: no-store` for authentication and
  sensitive data.
- Browser-delivered administrative UI additionally requires a nonce/hash-based
  Content Security Policy, frame denial or scoped `frame-ancestors`, CSRF
  defense, and secure `HttpOnly; SameSite` cookies if cookies are introduced.
- Server/version banners are suppressed.

### Idempotency and financial integrity

- Collection, Adjustment, expense, export, and sync mutations use the
  `Idempotency-Key` contract plus a client mutation UUID.
- Keys are scoped to tenant, authenticated user/device, operation, and
  normalized request hash. Reuse with different content is rejected and alerted
  when suspicious.
- Idempotency result, source write, audit evidence, and sync change feed are
  transactionally consistent.
- Retrying after a timeout returns the stored result; it never performs the
  financial operation twice.
- Concurrency uses strong ETags/`If-Match` or offline `base_version`.
- Universal last-write-wins is prohibited. Financial corrections use
  Adjustment or authorized void workflows.

### API inventory and versioning

- `docs/openapi/vasool-os-v1.yaml` is the allowlisted API inventory.
- CI diffs generated FastAPI OpenAPI against the approved contract and fails on
  undocumented routes or breaking changes.
- `/api/v1` changes follow the compatibility rules in the API specification.
- Deprecated routes have owner, usage telemetry, removal date, and supported
  mobile-version plan.
- Debug, health-detail, metrics, documentation, and administrative endpoints
  are private or disabled in production. Public health exposes no dependency
  topology.

## 10. Database, Cache, and Object Security

### PostgreSQL Row-Level Security and least privilege

- PostgreSQL is private-network only and accepts TLS-authenticated connections
  from approved application/worker/administration identities.
- Separate roles exist for application, worker, read-only reporting,
  migration, backup, monitoring, and break-glass administration. Shared human
  database accounts are prohibited.
- Runtime roles do not own tables, cannot create schemas/extensions, cannot
  bypass RLS, and receive only required table/function privileges.
- Each tenant transaction uses `SET LOCAL app.business_id`; forced Row-Level
  Security (RLS) and composite `(business_id, id)` foreign keys enforce defense
  in depth.
- Connection pools use transaction scope and reset state. A cross-tenant pool
  leakage test is a release gate.
- Storage volumes, replicas, WAL, snapshots, and temporary storage use managed
  AES-256-class encryption with KMS-controlled keys.
- Database logging excludes bind values for sensitive statements. Slow-query
  telemetry records normalized queries, not customer values.
- Audit tables are append-only for runtime roles and replicated to an external
  restricted log destination.

### Redis

- Redis is private, TLS protected where supported, authenticated, and separated
  by environment.
- It stores rate-limit/session cache and short-lived coordination state only.
  It is never the source of truth for Collections, Adjustments, audit, or sync.
- Keys have bounded TTLs and no plaintext bearer/refresh tokens or customer
  payloads.
- Eviction or loss may cause re-authentication or delayed work, never loss of a
  committed financial fact.

### Object storage

- Customer documents, expense receipts, and report exports use private buckets
  with public access blocked at account and bucket level.
- Object keys are opaque random values; user filenames are metadata only.
- Server-side KMS encryption, versioning, access logs, and lifecycle policies
  are mandatory.
- Downloads use short-lived, single-purpose signed URLs after authorization and
  are scoped to exact method/object/content disposition.
- Uploads enter a quarantine prefix, are scanned, validated, and promoted only
  after acceptance. Active content is served as attachment from an isolated
  download origin.

### Migrations

- Migrations are immutable, reviewed, tested on a production-scale clone, and
  executed by a temporary migration identity through CI/CD approval.
- Secrets and personal data are not embedded in revisions or migration logs.
- Destructive changes use expand-migrate-contract, verified backups, explicit
  data-owner approval, and a forward-repair plan.
- Large index/constraint operations use online patterns, lock/statement
  timeouts, and blocker monitoring.
- Application roles are re-granted least privilege after new objects are
  created; default privileges are tested.

### Secrets and key management

- Production secrets live in a managed secrets service; repository, images,
  CI variables printed to logs, `.env` files, tickets, and chat are prohibited
  secret stores.
- Workloads use short-lived cloud identities rather than static access keys.
- KMS/HSM protects JWT signing, database/object encryption, backup, and
  high-value signing keys with separate key purposes and administrators.
- Secret reads and key operations are audited and anomaly monitored.
- Rotation schedule: JWT signing 90 days, application/database credentials
  90 days or short-lived federation, third-party credentials per provider risk,
  immediate rotation after suspected exposure.
- Emergency rotation runbooks identify dependency order and validate that old
  credentials stop working.

## 11. Offline Security

Offline-first does not mean indefinitely authenticated.

### Local session policy

- Local unlock requires device authentication or an app PIN protected by a
  slow, salted verifier and rate-limited delay. The server password is never
  cached for offline comparison.
- Default offline authorization window is 24 hours after the last successful
  online authentication on a trusted device.
- A Business Owner may configure Field Collector access up to 72 hours after a
  documented risk decision. Owner, Super Admin, exports, role changes,
  Adjustments/void approval, and security settings never operate offline.
- After expiry, encrypted data and pending writes remain preserved but the UI
  locks until online re-authentication. The app does not delete unacknowledged
  Collections merely because a session expires.
- Device clock rollback does not extend the window. The app stores monotonic
  elapsed time plus last server time and treats large clock anomalies as risk.

### Sync queue protection

- Local entity write and queue append are one encrypted database transaction.
- Every mutation carries business, entity, client mutation UUID, base version,
  operation, created time, and canonical payload hash.
- Queue records are authenticated by database AEAD; sensitive payloads never
  appear in plaintext preferences, logs, crash reports, or notifications.
- Queue processing is ordered, bounded, exponential-backoff with jitter, and
  safe across app/process crashes.
- A successful server result is persisted before removing/marking the local
  queue item. Terminal conflict/rejection remains visible and recoverable.
- The server treats all offline timestamps and integrity state as untrusted and
  records server receipt/commit time separately.

### Device binding and revocation

- Refresh sessions and sync requests bind to registered `device_id`, user,
  business membership, app installation, and integrity/risk state.
- A device generates a non-exportable signing key where supported; its public
  key may be registered for future proof-of-possession. Adding mandatory
  request signing requires an API ADR and replay-safe canonicalization.
- Revocation blocks refresh and new sync uploads immediately when online.
  Downloaded revocation/security policy locks the local session.
- Remote wipe is best effort and must not be described as guaranteed. Security
  relies on encryption-key custody and token revocation, not on receiving a
  wipe command.

### Conflict integrity

- Customer/settings conflicts use versioned server state and field-aware merge
  only for approved fields.
- Assignment, schedule, deletion, and financial conflicts use explicit domain
  rules; delete tombstones win over stale edits.
- Collection facts are deduplicated, never last-write-wins, and never silently
  changed.
- Conflict decisions record actor, device, versions, strategy, reason, and
  resulting entity version in audit evidence.

## 12. Audit, Detection, and Monitoring

### Audit event contract

Security-relevant events include:

- login success/failure, lockout, MFA challenge and recovery;
- password reset request/completion and password change;
- access/refresh-token reuse, revocation, and logout-all;
- device registration, trust change, integrity failure, and revocation;
- role, permission, employee, branch, Assignment, and owner changes;
- customer creation/update/soft deletion and sensitive document access;
- Collection creation, metadata change, void, Adjustment request/approval,
  expense approval, sync conflict resolution, and reconciliation anomaly;
- report generation/export/download and bulk search;
- database migration, backup/restore, key/secret access and rotation;
- break-glass elevation, support access, policy change, and security-alert
  disposition.

Each event records:

| Field | Rule |
|---|---|
| `event_id` | Globally unique UUID |
| `occurred_at` | Trusted server UTC time |
| `event_type` and `result` | Stable allowlisted code and succeeded/denied/failed |
| `severity` | Informational, low, medium, high, critical |
| `business_id` | Tenant UUID where applicable |
| `actor_user_id`, `employee_id`, `device_id`, `session_id` | Opaque identifiers, nullable for system events |
| `request_id`, `source`, `ip`, user-agent/app version | Investigation correlation |
| `entity_type`, `entity_id`, versions | Target and before/after version metadata |
| `reason_code` | Required for privileged denial, void, Adjustment, delete, break-glass |
| `before`/`after` | Allowlisted changed fields only; sensitive values redacted |

Audit events never store passwords, bearer/refresh tokens, cryptographic keys,
full sync payloads, raw documents, or unnecessary customer contact values.

### Log integrity and retention

- Application security events write to the append-only audit table and a
  separate centralized log pipeline.
- Production runtime identities cannot update/delete audit records.
- Central storage uses retention lock/immutability and access separation from
  application administrators.
- Clock synchronization is monitored; event ordering uses server time and
  sequence IDs.
- Security logs retain at least 365 days online/searchable and longer immutable
  archive when legal/business policy approves. Final retention is a documented
  legal decision.
- Access to audit content is itself audited.

### Alerts

| Alert | Initial severity | Response target |
|---|---:|---:|
| Refresh-token reuse or signing-key anomaly | Critical | Immediate page |
| Cross-tenant authorization/RLS denial anomaly | Critical | Immediate page |
| Bulk export by unusual role/device/time | High | 15 minutes |
| Multiple owner/admin failures or MFA reset | High | 15 minutes |
| New high-risk/rooted device with financial writes | High | 15 minutes |
| Collection duplicate/reconciliation invariant failure | Critical | Immediate page |
| Audit pipeline gap or append-only violation | Critical | Immediate page |
| Backup/PITR failure or untested restore overdue | High | 30 minutes |
| WAF/rate spike, enumeration, sync abuse | Medium/High | 30 minutes |
| Secret/key access from new principal/location | Critical | Immediate page |

Alerts group duplicates, retain raw evidence, identify an accountable responder,
and require disposition. Detection logic is tested with safe simulated events
at least quarterly.

### Operational metrics

Monitor authentication success/failure, lockout, refresh/reuse, active sessions,
blocked devices, authorization denials, rate limits, request latency/errors,
idempotency replay/conflict, queue depth, sync lag, duplicate constraints,
reconciliation results, audit ingestion lag, database RLS denials, backup age,
restore-test age, certificate/key expiry, dependency vulnerabilities, and
unsupported app versions.

Metrics labels must not include customer IDs, names, phone numbers, tokens, or
unbounded tenant-controlled values.

## 13. Incident Response

Incident response follows preparation; detection and analysis; containment,
eradication, and recovery; and post-incident improvement, integrated with
business risk management.

### Roles

| Role | Responsibility |
|---|---|
| Incident Commander | Owns severity, decisions, timeline, coordination, and closure. |
| Security Lead | Investigation, containment strategy, evidence, threat assessment. |
| Engineering Lead | Application/infrastructure containment and remediation. |
| Data/Privacy Lead | Data-scope determination, privacy impact, notification advice. |
| Communications Lead | Approved customer, partner, executive, and public communication. |
| Scribe | Immutable timeline, decisions, actions, evidence references. |

One person may hold multiple roles in a small team, but Incident Commander and
high-risk change approver should be separated when possible.

### Severity

| Severity | Example | Target |
|---|---|---|
| SEV-1 Critical | Confirmed cross-tenant disclosure, signing-key compromise, financial tampering, destructive outage | Acknowledge 15 min; continuous response |
| SEV-2 High | Privileged account takeover, lost owner device with active session, credible bulk export | Acknowledge 30 min |
| SEV-3 Medium | Contained malware signal, repeated abuse, non-exploited high vulnerability | Acknowledge 4 hours |
| SEV-4 Low | Low-impact policy/control issue | Next business day |

Legal and contractual notification clocks begin when the relevant legal
threshold is met, not when engineering finishes investigation. Counsel/privacy
lead determines applicable obligations.

### Common response sequence

1. Create restricted incident record and immutable timeline.
2. Preserve logs, cloud audit, database/WAL evidence, affected device/session
   identifiers, builds, hashes, and configuration before destructive changes.
3. Classify severity, assets, tenants, data categories, time window, and known
   attacker access.
4. Contain with the narrowest safe action; do not destroy evidence.
5. Rotate/revoke credentials and keys in dependency order.
6. Eradicate root cause, scan for persistence, and validate clean artifacts.
7. Restore from known-good state, reconcile financial facts, and monitor for
   recurrence.
8. Communicate factual, approved updates without unsupported assurances.
9. Complete a blameless post-incident review with owners and deadlines.

### Suspicious login

1. Raise risk, challenge with MFA, and restrict sensitive actions.
2. Notify the user through an independent trusted channel with session/device
   review.
3. Revoke the suspicious session; revoke all families if compromise is likely.
4. Rate/block abusive source signals without permanently harming shared mobile
   carrier IPs.
5. Review subsequent exports, role changes, collection modifications, and
   device registrations.
6. Require password reset only when credential compromise is supported; do not
   train users to reset on every noisy alert.

### Token compromise

1. Identify access token, session, token family, user, device, tenant, and key
   exposure scope.
2. Revoke affected family/session; increment security version for broader user
   revocation.
3. If signing key may be exposed, remove it from signing, publish replacement,
   reject compromised `kid`, revoke sessions as required, and rotate dependent
   secrets.
4. Search `jti`/session/request activity for unauthorized actions and preserve
   evidence.
5. Reconcile financial mutations and notify affected parties based on verified
   impact.

### Lost or stolen device

1. Owner/manager/support verifies the reporter without relying on the lost
   device.
2. Mark device blocked, revoke its sessions/token families, and prevent future
   sync upload/refresh.
3. Review last activity, integrity signals, pending/replayed mutations,
   exports, and sensitive reads.
4. Issue replacement-device onboarding; never copy the old database key.
5. Send best-effort wipe/lock command if available, while communicating that
   encryption and revocation—not remote wipe—are the security controls.

### Data breach

1. Contain access and preserve evidence.
2. Determine affected tenants, individuals, fields, record counts, geography,
   time range, and whether encryption keys were also exposed.
3. Engage legal/privacy decision makers and insurers/forensics providers when
   contracted.
4. Prevent further access, rotate credentials, remediate root cause, and
   independently validate containment.
5. Notify authorities/customers/individuals according to applicable law and
   contract using verified facts.
6. Provide monitoring or remediation appropriate to the exposed data.

### Backup restoration and disaster recovery

- Recovery objectives are RPO 5 minutes and RTO 60 minutes, subject to approved
  production service design.
- Restore uses a clean isolated environment, known-good infrastructure code,
  verified images, KMS access, latest valid base backup, and continuous WAL to
  the selected recovery point.
- Before cutover, validate schema/migration version, tenant RLS, row counts,
  foreign keys, latest collection totals, sync sequence, audit continuity,
  object references, and application smoke tests.
- Reconcile local device mutations received around the outage through
  idempotency; never import uncontrolled device databases directly.
- Restore exercises occur quarterly; automated restore/integrity tests occur
  monthly. Actual RPO/RTO is recorded.
- Cross-account/region immutable copies protect against credential compromise,
  ransomware, and operator deletion.

## 14. Privacy by Design

- Define purpose and owner for every personal field before collection.
- Default to the minimum data required for collection operations.
- Avoid government identifiers and sensitive documents unless a separately
  approved feature has clear necessity, retention, access, and deletion rules.
- Provide clear in-product notice for collection, device signals, notifications,
  exports, and optional permissions.
- Enforce tenant and role scopes for access, correction, export, retention, and
  deletion workflows.
- Separate operational analytics from personal identity; use aggregation or
  pseudonymous identifiers.
- Do not sell personal data or use it for unrelated advertising/profiling.
- Retention is data-class specific, legally reviewed, and automatically
  enforced. Offline tombstones outlive the maximum offline window.
- Deletion requests do not erase financial/audit records that must be retained;
  access is restricted and identifiers are minimized where legally permitted.
- Third-party processors receive only necessary fields under reviewed terms and
  deletion/incident obligations.
- Privacy threat modeling accompanies every new data field, integration,
  analytics event, and export.

## 15. Compliance and OWASP Mapping

### OWASP Mobile Top 10 2024

| Risk | Vasool OS control |
|---|---|
| M1 Improper Credential Usage | No embedded secrets; secure token storage; rotation; redacted logs. |
| M2 Inadequate Supply Chain Security | Lockfiles, SBOM, provenance, dependency scanning, protected CI/signing. |
| M3 Insecure Authentication/Authorization | Server-side JWT/session/RBAC/tenant enforcement, MFA, device trust. |
| M4 Insufficient Input/Output Validation | Closed models, deep-link/file validation, explicit response schemas. |
| M5 Insecure Communication | TLS 1.3, hostname verification, SPKI pins and rotation. |
| M6 Inadequate Privacy Controls | Data minimization, permission discipline, safe notifications, retention. |
| M7 Insufficient Binary Protections | Obfuscation, signature/integrity checks, anti-debug/hook risk signals. |
| M8 Security Misconfiguration | Release hardening, no debug endpoints, environment separation, CI gates. |
| M9 Insecure Data Storage | Authenticated encrypted DB, device-bound keys, backup exclusion. |
| M10 Insufficient Cryptography | OS RNG, reviewed AEAD, Keystore/Keychain/KMS, versioned key rotation. |

### OWASP API Security Top 10 2023

| Risk | Vasool OS control |
|---|---|
| API1 Broken Object Level Authorization | Tenant/branch/Assignment checks on every object plus RLS. |
| API2 Broken Authentication | Short access tokens, rotating refresh families, MFA, rate/risk controls. |
| API3 Broken Object Property Level Authorization | Closed request/response models and field allowlists. |
| API4 Unrestricted Resource Consumption | Bounded payloads, queries, pagination, sync, exports, timeouts, quotas. |
| API5 Broken Function Level Authorization | Permission matrix, deny-by-default, method/action tests. |
| API6 Unrestricted Access to Sensitive Business Flows | Export/collection/password flow-specific limits and step-up controls. |
| API7 Server-Side Request Forgery | No arbitrary URLs, egress allowlists, metadata/private-address blocking. |
| API8 Security Misconfiguration | Hardened edge/app/database, private admin surfaces, config scanning. |
| API9 Improper Inventory Management | Approved OpenAPI inventory, version/deprecation ownership, CI diff. |
| API10 Unsafe Consumption of APIs | Allowlisted providers, signed/authenticated callbacks, validation, timeouts, minimal data. |

### Secure development standard

- Threat model before implementation and after material data/trust changes.
- Two-person review for authentication, authorization, crypto, sync, financial
  integrity, migrations, infrastructure, and CI/signing changes.
- Static analysis, secret scanning, dependency/license/SBOM scanning, IaC/image
  scanning, and tests run on every pull request.
- Fuzz/property tests cover parsers, UUID/date/money validation, authorization
  scopes, sync state machines, and idempotency.
- Production dependencies are pinned and updated through reviewed automated
  pull requests.
- No package is added without purpose, maintenance, license, vulnerability, and
  transitive-dependency review.
- Critical/high vulnerabilities block release unless Security records a
  time-bounded exception and compensating controls.
- Security defects receive tests that prove the vulnerability and prevent
  regression without publishing exploit details prematurely.

## 16. Security Release Checklist

### Architecture and governance

- [ ] Threat model is current and covers every changed trust boundary/data flow.
- [ ] Data classification, privacy purpose, retention, and owner are recorded.
- [ ] Required ADRs and security exceptions are approved and unexpired.
- [ ] No core entity, tenant, offline, or immutable-history invariant drifted.
- [ ] Roles, permissions, separation of duties, and break-glass flows are tested.
- [ ] API/OpenAPI and database contracts agree on identity, tenant, version, and audit behavior.

### Authentication and authorization

- [ ] Password hashing parameters are benchmarked and long-password-safe.
- [ ] Access-token algorithm/issuer/audience/key ID/expiry validation is strict.
- [ ] Refresh rotation, replay detection, revocation, idle, and absolute expiry pass tests.
- [ ] MFA and recovery are enforced for privileged roles.
- [ ] Logout current/all devices and lost-device revocation pass end-to-end tests.
- [ ] Object, function, property, branch, Assignment, and cross-tenant tests deny by default.
- [ ] Privilege changes invalidate cached authorization promptly.

### Data and financial integrity

- [ ] Collection facts cannot be edited through API, sync, database role, or admin UI.
- [ ] Adjustment/void approval and audit requirements are enforced.
- [ ] Idempotent retry and concurrent partial-payment tests create no duplicates/overpayments.
- [ ] Soft-delete/tombstone behavior is consistent across server and mobile.
- [ ] Reconciliation detects schedule, pending projection, report, and collection drift.
- [ ] Export and document access is scoped, logged, encrypted, and expiry bounded.

## 17. Mobile Security Checklist

- [ ] MASVS-aligned storage, crypto, auth, network, platform, code, resilience, and privacy tests pass.
- [ ] Refresh tokens and wrapping/signing keys use correctly configured Keychain/Keystore protection.
- [ ] Local database, indexes, queue, caches, temporary files, and migrations are encrypted/authenticated.
- [ ] Sensitive files and secure items are excluded from platform/cloud backup.
- [ ] Access tokens remain memory-only and all secrets/customer values are redacted from logs/crashes.
- [ ] Release TLS verifies hostname/system trust and active + backup SPKI pins.
- [ ] Pin rotation and emergency recovery are rehearsed without a bypass.
- [ ] Root/jailbreak, debugger, hook, signature, app attestation, and old-version signals reach backend risk policy.
- [ ] Production build is non-debuggable, obfuscated, correctly signed, and contains no test endpoints/secrets.
- [ ] Local lock, biometric change, clock rollback, offline expiry, logout, and key destruction are tested.
- [ ] Clipboard, screenshots/app switcher, notifications, analytics, and deep links do not leak sensitive data.
- [ ] Permissions are just-in-time, minimal, optional where possible, and denial-safe.
- [ ] Lost-device revocation blocks refresh and upload while preserving server evidence.
- [ ] Offline queue crash recovery, replay, conflict, and tombstone cases pass.

## 18. Backend and API Security Checklist

- [ ] TLS 1.3, HSTS, certificate monitoring, request/body limits, and safe proxy headers are configured.
- [ ] CORS is disabled or exact allowlisted; browser security headers are verified.
- [ ] OpenAPI contains every public route and CI detects undocumented/breaking changes.
- [ ] Pydantic request models reject unknown/oversized/invalid fields and response models expose minimum properties.
- [ ] SQL is parameterized and file/object/URL inputs cannot traverse or trigger SSRF.
- [ ] Authentication endpoints resist enumeration, brute force, credential stuffing, and token replay.
- [ ] Rate limits cover IP, user, tenant, device, endpoint, and sensitive flows.
- [ ] Tenant context is transaction local; application/worker roles cannot bypass forced RLS.
- [ ] Idempotency request hashes, replayed responses, ETags, and base versions are correct.
- [ ] Logs/errors contain request IDs and no tokens, secrets, SQL, stack traces, or personal payloads.
- [ ] Redis loss cannot lose financial facts; queue/worker retries are bounded and idempotent.
- [ ] Documents are quarantined/scanned and downloads use authorized short-lived URLs.
- [ ] Audit events cover required success, denial, failure, actor, device, tenant, and reason.
- [ ] Health/docs/metrics/admin surfaces reveal no topology and are private or disabled.

## 19. Deployment and Infrastructure Security Checklist

- [ ] Production, staging, development, CI, and backup accounts/projects are separated.
- [ ] Administrative access uses SSO, phishing-resistant MFA, JIT roles, and no shared accounts.
- [ ] Networks default deny; database, Redis, object administration, metrics, and workers are private.
- [ ] Workloads use short-lived identities and managed secrets; no production `.env` or static cloud keys.
- [ ] KMS key purposes/administrators are separated and key/secret reads alert.
- [ ] Containers run non-root, read-only where possible, minimal capabilities, pinned digest, scanned image, and bounded resources.
- [ ] CI runners are isolated; untrusted pull requests cannot access secrets/signing identities.
- [ ] Protected branches require review and passing security/quality checks.
- [ ] Mobile and container artifacts have provenance/SBOM and are signed through protected release workflows.
- [ ] Infrastructure as code is reviewed/scanned; console drift is detected.
- [ ] WAF/DDoS, egress restrictions, DNS, certificate, dependency, and expiry monitoring are active.
- [ ] PostgreSQL encryption, roles, RLS, logging, autovacuum, PITR, and migration identity are verified.
- [ ] Object public-access blocks, KMS encryption, versioning, lifecycle, and access logging are verified.
- [ ] Backups are encrypted, immutable, cross-account/region, monitored, and successfully restored.
- [ ] Central logs are immutable, time synchronized, access controlled, and alert delivery is tested.
- [ ] RPO/RTO, failover, rollback, and incident contact paths are exercised before launch.

## 20. Penetration Testing and Assurance

### Schedule

- independent assessment before public beta;
- full mobile/API/cloud penetration test before production launch;
- at least annually thereafter;
- targeted retest after material authentication, authorization, sync,
  cryptography, payment/collection integrity, tenancy, infrastructure, or
  third-party integration changes;
- continuous automated scanning complements but never replaces manual testing.

### Scope

The engagement includes:

- Android and iOS release binaries, local storage, IPC/deep links, backup,
  screenshots/clipboard, runtime tampering, hooks, root/jailbreak behavior,
  attestation, and certificate pinning/rotation;
- login, password recovery, MFA, refresh rotation/reuse, session/device
  management, logout-all, account enumeration, and rate limits;
- every API operation for BOLA, BFLA, property authorization, mass assignment,
  injection, SSRF, resource exhaustion, and unsafe third-party handling;
- cross-business, cross-branch, Assignment, nested UUID, filter, export, and
  sync authorization;
- collection duplication, partial-payment races, immutable-field bypass,
  Adjustment/void approvals, idempotency, offline replay, conflict and tombstone
  abuse;
- PostgreSQL RLS/pool context, Redis, object storage, signed URLs, logs, backups,
  IAM, network boundaries, secret/KMS use, CI/CD and supply chain;
- privacy leakage through logs, errors, analytics, notifications, exports, and
  crash reporting.

Testing follows OWASP MASVS/MASTG and API Security guidance, includes
authenticated accounts for every role and at least two isolated test tenants,
and occurs in an environment representative of production without using real
customer data.

### Deliverables and remediation

- executive summary, methodology, scope limitations, evidence, reproducible
  findings, affected assets, severity, business impact, and remediation;
- severity uses CVSS as an input plus tenant/financial/privacy context;
- Critical: immediate containment and fix target within 7 days;
- High: fix target within 30 days;
- Medium: fix target within 90 days;
- Low: risk-managed backlog;
- every Critical/High finding receives independent retest before release or
  closure;
- fixes add regression tests and threat-model/control updates;
- reports and exploit material remain restricted, encrypted, and access logged.

## 21. Security Exceptions and Review

An exception records control, business justification, affected assets/data,
threat/risk, compensating controls, accountable owner, approver, issue link,
start date, expiry no longer than 90 days, monitoring, and remediation plan.
Exceptions cannot waive legal obligations, hide customer impact, or silently
disable tenant isolation, audit, collection integrity, encryption, or backup.

Security reviews this standard quarterly and when:

- a new data category, role, export, integration, or administrative surface is
  introduced;
- authentication, offline duration, sync/conflict, cryptography, storage, or
  tenancy changes;
- a Critical/High incident or penetration-test finding occurs;
- OWASP/platform guidance materially changes;
- a new country, contractual requirement, or regulated customer segment is
  targeted.

AI coding assistants must not weaken or bypass these controls, introduce a
second authentication/authorization architecture, log restricted values,
disable TLS validation/RLS/idempotency, change security-sensitive API contracts,
or add security/cryptographic packages without human approval and the required
ADR.
