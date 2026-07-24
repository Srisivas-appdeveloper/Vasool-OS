# Vasool OS Monitoring and Observability Standard

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Approved architecture baseline |
| Owner | Vasool OS Site Reliability Engineering |
| Last updated | 2026-07-24 |
| Next review | 2026-10-24 |
| Applies to | Flutter Mobile App, FastAPI Backend, PostgreSQL, Redis/Valkey, Admin Panel, Marketing Website, infrastructure, edge, delivery, and business-safe operational analytics |
| Related standards | `01_PRODUCT_VISION.md`, `06_SECURITY_ARCHITECTURE.md`, `13_DEPLOYMENT.md`, `16_PRODUCTION_INFRASTRUCTURE.md` |

This document is the official observability standard for Vasool OS. It defines
what the platform must reveal, how telemetry is correlated and protected, which
conditions alert people, and how incidents are managed. It does not implement
instrumentation or provision monitoring services.

Where this document conflicts with privacy, audit, or incident controls in
`06_SECURITY_ARCHITECTURE.md`, the stricter security control applies. Runtime
topology and recovery objectives remain governed by
`16_PRODUCTION_INFRASTRUCTURE.md`.

## 1. Purpose and Outcomes

Observability exists to answer four questions quickly:

1. **Are users able to complete their work?**
2. **Is financial and synchronization data correct and current?**
3. **Where is a failure occurring and which release caused it?**
4. **What action will restore service without harming data?**

The platform must detect high-impact failures before most customers report
them, reduce time to isolate root cause, make release regressions visible, and
provide trustworthy evidence for service levels, security investigation, and
product decisions.

Telemetry is not a second customer database. It must be minimal, bounded,
redacted, access-controlled, and retained only as long as its operational or
legal purpose requires.

## 2. Observability Principles

1. **User experience first.** Availability, latency, correctness, and data
   freshness are primary; CPU and memory explain them.
2. **Offline-first is observable.** Local write success, queue age, sync
   eligibility, rejection, conflict, and reconciliation are distinct outcomes.
3. **Four correlated signals.** Metrics show scale and trend, logs explain
   events, traces show causality and latency, and events mark state changes.
4. **One correlation vocabulary.** Release, environment, service, request,
   trace, device installation, sync operation, and safe tenant surrogate are
   consistent across signals.
5. **Measure business outcomes on the server.** Mobile analytics can describe
   experience but cannot authoritatively count money, Collections, revenue, or
   tenant records.
6. **Metrics are bounded.** No user, customer, device, record, request, trace,
   session, or raw Business UUID becomes a Prometheus label.
7. **Logs are structured and safe.** No secrets, tokens, customer contact
   details, notes, documents, or raw payment payloads.
8. **Sample deliberately.** Preserve all errors and rare critical workflows;
   sample healthy high-volume traces according to an approved budget.
9. **Alert on action.** Every alert has an owner, severity, evidence, runbook,
   response target, deduplication key, and test.
10. **Absence is a signal.** Missing telemetry, stopped scrapes, stalled audit
    export, and silent scheduled jobs alert independently.
11. **Monitoring is isolated from production.** Application failure cannot
    erase monitoring evidence, and monitoring failure cannot block a Collection.
12. **Dashboards and alerts are reviewed artifacts.** Changes follow the same
    pull-request, promotion, and rollback controls as application changes.

## 3. Service Objectives and Measurement

Initial objectives inherit the approved platform baselines:

| Capability | Service-level objective |
|---|---:|
| API availability | 99.9% per calendar month, excluding approved maintenance |
| Marketing Website availability | 99.9% per calendar month |
| Admin Panel availability | 99.5% per calendar month |
| Normal API commands | p95 below 500 ms, with stricter endpoint budgets where defined |
| Database recovery point | 5 minutes or less |
| Database recovery time | 60 minutes or less |
| Mobile crash-free sessions | At least 99.5% |
| Eligible sync mutations completed within 5 minutes of usable connectivity | At least 99% |
| Durable local writes | At least 99.9% |
| System-created duplicate Collections | Fewer than 1 per 10,000 attempts |

### 3.1 Availability indicators

API good events are authenticated or intentionally public requests that:

- reach the approved API origin;
- produce the contractually correct status;
- complete within the endpoint latency threshold;
- do not violate a financial or tenant-integrity invariant.

Expected client rejection such as validation failure, expired credentials, and
rate limiting is reported separately and is not automatically a server error.
An increase can still reveal a product or security incident.

Website and Admin availability use external synthetic success plus real-user
page experience. Health endpoint success alone is insufficient.

### 3.2 Error budgets

A 99.9% monthly objective permits approximately 43 minutes of bad time in a
30-day month. Error-budget burn is shown continuously.

Initial multi-window page policy:

- fast burn: 14.4× budget consumption over 1 hour, confirmed over 5 minutes;
- sustained burn: 6× over 6 hours, confirmed over 30 minutes;
- slow burn: 1× over 3 days creates an urgent ticket rather than waking on-call.

Thresholds are tuned after four weeks of representative production data but may
not be weakened merely to silence an actionable failure.

### 3.3 Data-quality indicators

Availability cannot hide incorrect records. Separate indicators cover:

- duplicate constraint violations and idempotency replays;
- reconciliation mismatches;
- unresolved sync conflicts and maximum conflict age;
- server-acknowledged mutations missing from subsequent change feeds;
- report/source-ledger differences;
- audit-event coverage for sensitive mutations;
- object metadata pointing to missing documents;
- late or missing business aggregate refreshes.

Any confirmed tenant leakage, missing committed Collection, duplicate financial
effect, or corrupted total is a severity-one incident even if the API is
available.

## 4. Monitoring Architecture Diagram

```mermaid
flowchart LR
    subgraph CLIENTS["Client telemetry"]
        MOB["Flutter App\nSentry errors, ANR, performance\nbounded offline telemetry"]
        ADM["Admin Panel\nSentry + Web Vitals"]
        WEB["Marketing Website\nSentry + Web Vitals + synthetics"]
    end

    subgraph PLATFORM["Production platform"]
        EDGE["Cloudflare / Nginx\nedge and access telemetry"]
        API["FastAPI replicas\nOpenTelemetry + Prometheus metrics"]
        WORK["Sync/report workers\nOpenTelemetry + queue metrics"]
        PG["PostgreSQL\nprovider metrics + exporter"]
        REDIS["Redis/Valkey\nprovider metrics + exporter"]
        HOST["Hosts/containers/LB/object storage\nprovider metrics + exporters"]
    end

    MOB -->|"sanitized errors/performance"| SENTRY["Sentry\nmobile, backend, admin, website projects"]
    ADM --> SENTRY
    WEB --> SENTRY

    EDGE --> AGENT["OTel Collector / Alloy agents\nredact, enrich, batch"]
    API --> AGENT
    WORK --> AGENT
    HOST --> AGENT
    AGENT --> GATE["Redundant regional OTel gateways\nmemory limit, retry, routing, sampling"]

    API --> PROM["Prometheus\nservice metrics + recording rules"]
    WORK --> PROM
    PG --> PROM
    REDIS --> PROM
    HOST --> PROM
    GATE --> PROM

    GATE --> LOKI["Loki\nstructured operational logs"]
    GATE --> TEMPO["Tempo or approved OTLP trace store\ndistributed traces"]
    API --> SENTRY

    AUDIT["Append-only audit pipeline"] --> IMM["Independent immutable security archive"]
    GATE --> IMM

    UPTIME["Independent uptime monitoring\nmulti-location synthetics"] --> ALERT["Alertmanager / Grafana Alerting"]
    PROM --> ALERT
    LOKI --> ALERT
    SENTRY --> ALERT
    IMM --> ALERT

    PROM --> GRAF["Grafana\nmetrics, logs, traces, events"]
    LOKI --> GRAF
    TEMPO --> GRAF
    UPTIME --> GRAF
    DEPLOY["GitHub and deployment events"] --> GRAF
    ALERT --> ONCALL["On-call routing\npage, ticket, security escalation"]
```

### 4.1 Stack responsibilities

| Component | Primary responsibility | Must not become |
|---|---|---|
| OpenTelemetry SDKs | Standard application metrics, traces, log correlation, context propagation | A vendor-specific domain API |
| OTel Collector/Grafana Alloy | Receive, redact, enrich, batch, retry, sample, and route telemetry | The only copy of audit evidence |
| Prometheus | Operational time-series metrics and recording rules | A customer-level analytics database |
| Grafana | Correlated dashboards, exploration, SLO views, and alert visibility | An authorization bypass to raw production data |
| Loki | Structured operational logs using low-cardinality indexed labels | A store indexed by user/customer/request/trace IDs |
| Tempo or approved OTLP store | Distributed trace storage and trace-to-log correlation | A source of financial truth |
| Sentry | Release-aware crashes, exceptions, ANRs, frontend/mobile performance, issue ownership | The primary business metric or audit store |
| Uptime service | Independent multi-region synthetic monitoring | A probe that mutates real financial records |
| Alertmanager/Grafana Alerting | Grouping, routing, inhibition, silencing, notification | The source of alert definitions without version control |
| Immutable security archive | Long-retention audit/security evidence | A general developer debug log |

Prometheus and Loki do not replace a trace backend. Tempo is the recommended
open-source trace store because it integrates with Grafana; another
OpenTelemetry-compatible backend may be selected through an ADR.

### 4.2 Deployment pattern

- Applications and host agents send OTLP to at least two regional Collector
  gateways.
- Gateways are stateless, load-balanced, health-monitored, and horizontally
  scalable.
- Agents buffer only bounded telemetry and drop by an explicit priority policy
  when downstream storage is unavailable.
- Production telemetry storage is separate from application compute and uses
  private networking.
- Observability credentials are write-only at producers and read-only by role
  at consumers.
- The Collector exposes its own receive, export, queue, retry, refusal, memory,
  and dropped-item metrics.
- A second sink receives critical security and audit events so compromise of the
  application logging path does not erase evidence.
- Monitoring services have backups, capacity alerts, and their own external
  health checks.

## 5. Common Telemetry Contract

### 5.1 Resource identity

Every server-side metric, log, trace, and event uses the applicable bounded
resource fields:

| Field | Example/rule |
|---|---|
| `service.name` | `vasool-api`, `vasool-sync-worker`, `vasool-admin`, `vasool-website` |
| `service.namespace` | `vasool-os` |
| `service.version` | Immutable application version or commit |
| `deployment.environment.name` | `development`, `staging`, `production` |
| `cloud.provider` / region / zone | Provider metadata, never user-controlled |
| `service.instance.id` | Runtime instance identifier; not a Prometheus business label |
| `telemetry.sdk.*` | OpenTelemetry SDK identity |

Use current OpenTelemetry semantic conventions. Changing a stable metric,
attribute, event, or log-field meaning is a versioned contract change.

### 5.2 Correlation identifiers

| Identifier | Purpose | Rules |
|---|---|---|
| `trace_id`, `span_id` | Distributed request causality | Searchable structured metadata, never an indexed Loki/Prometheus label |
| `request_id` | Human support and proxy correlation | Generated/validated at edge; returned in safe error responses |
| `sync_operation_id` | One sync invocation across batches/retries | Random opaque value; no record payload |
| `mutation_id` | Idempotent offline mutation correlation | Logged only when operationally needed and access-controlled |
| `release` | Regression and deployment correlation | Bounded immutable version |
| `installation_surrogate` | Mobile reliability cohort | Rotatable, non-advertising identifier; never hardware serial/IMEI |
| `business_surrogate` | Restricted investigation correlation | HMAC/pseudonymous, rotated by policy; never a metric label |

Incoming `traceparent` and `tracestate` are validated. Untrusted baggage is not
blindly copied to logs, metrics, database queries, or downstream requests.
Personal data and authorization decisions must not be propagated in baggage.

### 5.3 Time

- All servers use synchronized UTC clocks with drift monitoring.
- Telemetry stores UTC timestamps; dashboards may display the viewer's timezone.
- Business metrics retain the Business timezone used for day boundaries.
- Mobile events include device event time and server receipt time. Reports do
  not silently trust a manipulated device clock.

## 6. Metrics Standard

### 6.1 Naming and labels

- Use OpenTelemetry and Prometheus base-unit naming conventions.
- Counters end in `_total`; durations use seconds and histograms.
- Histograms have reviewed buckets aligned to performance budgets.
- Routes use templates such as `/api/v1/customers/{id}`, never raw URLs.
- Status may use bounded class or approved code values.
- Initialize known bounded series to zero to distinguish no events from missing
  telemetry.
- Recording rules precompute expensive dashboard and SLO expressions.
- Every metric has description, type, unit, owner, label set, source, privacy
  class, expected cardinality, and retirement plan.

Approved common metric labels are normally limited to:

- service;
- environment;
- region/zone;
- route template;
- HTTP method and bounded status/result class;
- operation type;
- queue name from an allowlist;
- app platform, release, and release channel;
- error/reason code from an allowlist.

Never use Business, Customer, Collector, user, device, session, request, trace,
mutation, document, IP, phone, email, free text, or monetary amount as a metric
label. Business breakdown belongs in protected analytical queries.

### 6.2 Application and API KPIs

| KPI | Definition | Primary dimensions | Target/use |
|---|---|---|---|
| Active users | Unique authenticated users with a valid server activity event during day/week/month | Time period, role class; calculated in protected analytics | Adoption, not Prometheus cardinality |
| Active businesses | Unique businesses with valid activity | Period, plan/region if approved | Executive adoption |
| Login success rate | Successful login completions ÷ valid login attempts | Client platform, app version, reason class | Detect auth and release failure |
| API request rate | Completed requests per second | Service, route template, method, status class | Traffic and saturation |
| API response time | Histogram from accepted request to response completion | Route template, method, status class | p50/p90/p95/p99 |
| API server-error rate | 5xx and uncaught server errors ÷ eligible requests | Service, route template, release | SLO/error budget |
| Validation rejection rate | 4xx contract violations ÷ attempts | Route template, reason code, release | Client/API mismatch |
| Unauthorized rate | 401/403 outcomes ÷ authenticated attempts | Route template, reason class | Session/security health |
| In-flight requests | Current accepted requests | Service/instance operational view | Saturation |
| External dependency latency | Request duration by approved dependency | Dependency, operation, outcome | Provider isolation |
| Worker throughput | Completed jobs per second | Queue, job type, outcome | Capacity |
| Queue age | Age of oldest ready job | Queue | User freshness |
| Collection workflow time | User-visible full-collection duration | Platform/release/device class | Product target under 30 seconds |
| Collection completion rate | Expected occurrences with a terminal outcome ÷ due occurrences | Protected business aggregate | Field effectiveness |

### 6.3 Offline synchronization KPIs

Definitions must keep different failure causes visible:

| KPI | Definition |
|---|---|
| Local write success | Durable local commits ÷ local commit attempts |
| Pending mutation count | Current queued mutations by bounded state and age bucket |
| Eligible sync success | Server-accepted eligible mutations ÷ eligible attempted mutations |
| Sync freshness | Time from stable usable connectivity to server acknowledgement |
| End-to-end mutation age | Time from local commit to accepted server state |
| Sync rejection | Rejected mutations by allowlisted reason: auth, validation, authorization, version, invariant |
| Retry count | Retry attempts by operation and reason class |
| Conflict rate | Mutations entering explicit conflict ÷ processed mutations |
| Conflict age | Age distribution and oldest unresolved conflict |
| Duplicate prevention | Idempotency replays safely resolved and constraint violations |
| Change-feed lag | Server cursor head minus client's last confirmed cursor, expressed as age/count |
| Reconnect pressure | Clients and mutations resuming after an outage per minute |

“Sync failed” must not combine no network, captive portal, timeout, server
failure, authentication expiry, invalid data, conflict, and permanent
authorization rejection.

### 6.4 Flutter Mobile App KPIs

| KPI | Measurement rule |
|---|---|
| Crash-free sessions/users | Sentry release and platform cohorts |
| ANR/frozen frame rate | Platform-supported app-hang and rendering signals |
| Cold/warm launch | To first useful local screen, not only process creation |
| Screen load | Local query + domain processing + state update + visible rendering |
| Customer search latency | Keystroke debounce completion to visible results |
| Record-payment latency | Confirm action to durable local commit and visible success |
| Local database latency/failure | Operation type and bounded result, without entity IDs |
| Memory/CPU/battery/network | Sampled diagnostics by device performance class, OS, and release |
| App version health | Active supported versions, upgrade adoption, release channel |
| Connectivity quality | Offline, usable, degraded, captive/unknown where detectable |
| Telemetry delivery | Buffered, sent, dropped, rejected, and queue size |

Mobile telemetry:

- uses a bounded encrypted queue and exponential backoff;
- never delays local writes, screen rendering, or application exit;
- respects consent and privacy policy;
- applies data and battery budgets;
- drops DEBUG and low-value performance samples before errors or critical
  integrity events;
- cannot be remotely configured to collect forbidden fields;
- records release, platform, OS version, device performance class, and locale
  only when operationally justified.

### 6.5 Web KPIs

Admin and Website capture:

- availability and correct-page synthetic checks;
- Core Web Vitals: LCP, INP, and CLS by bounded page template/device class;
- navigation and server-render latency;
- JavaScript error and failed-resource rate;
- API/form success and validation outcome;
- consent and analytics initialization health;
- CDN cache hit, origin latency, bandwidth, and error status;
- deployment version and browser family using bounded cohorts.

Marketing conversions are analytics events, not operational Prometheus series.
Demo-request submissions are counted server-side and protected from bot traffic.

### 6.6 PostgreSQL metrics

Monitor:

- availability and primary/standby role;
- connection use, waits, pool saturation, and reserved capacity;
- transaction/commit/rollback rate;
- query duration distribution and approved slow-query fingerprints;
- active, idle, idle-in-transaction, and long-running sessions;
- lock waits, deadlocks, statement timeout, and canceled query count;
- cache hit, rows scanned/returned, temp bytes, and sequential-scan trend;
- WAL rate, archive success/age, replication lag, checkpoint behavior;
- table/index size, storage used/forecast, bloat, vacuum/analyze age;
- IOPS, throughput, CPU, memory, disk latency, and burst/credit balance where
  applicable;
- backup age, duration, size sanity, PITR continuity, and restore-test age;
- RLS/tenant-policy denials and migration events.

Query text and bind parameters are not exported by default. Slow-query
fingerprints normalize literals and undergo privacy review.

### 6.7 Redis/Valkey metrics

Monitor:

- availability, role, failover, and replication lag;
- operation rate and p50/p95/p99 command latency;
- connected/rejected clients and connection saturation;
- used memory, fragmentation, max memory, and growth;
- cache hits/misses by bounded cache family;
- eviction, expiry, key count, and unexpected persistent-key growth;
- blocked clients, slow log count, command error/timeout;
- persistence status where a durable queue is approved;
- queue length, oldest item age, retry/dead-letter count;
- network and CPU.

Unexpected eviction is zero for correctness-sensitive instances. Redis failure
must never imply loss of a committed Collection.

### 6.8 Infrastructure metrics

Cover Cloudflare, load balancers, Nginx, hosts/containers, object storage,
networks, certificates, DNS, CI/CD, and observability itself:

- CPU utilization/throttling/load;
- memory working set, pressure, OOM/restarts;
- disk utilization, inode use, latency, IOPS, filesystem read-only state;
- network throughput, errors, drops, connection tracking, NAT exhaustion;
- target health, request rate, status, latency, active connections;
- container desired/running count, restart and deployment health;
- WAF action rate, rate-limit action, bot/origin bypass attempts;
- object request error/latency, storage growth, replication/versioning failures;
- DNS resolution and TLS handshake success, certificate days remaining;
- deployment frequency, lead time, change failure, rollback, recovery time;
- Prometheus scrape/rule failure, Collector drop/export failure, Loki/Tempo
  ingestion/query failure, dashboard datasource failure, and alert delivery
  failure.

### 6.9 Business KPIs

Business metrics are generated from authoritative PostgreSQL data through
read-safe incremental aggregates or a future analytical store. They are not
derived from logs and do not use high-cardinality Prometheus labels.

| KPI | Canonical definition |
|---|---|
| Collections today | Sum and count of valid Collection receipts in the Business timezone, excluding voids and non-receipt statuses |
| Pending Collections | Due Occurrences without a terminal accepted outcome as of the reporting cutoff |
| Collected amount | Accepted Collection amount net of approved voids/Adjustments |
| Revenue | Must use an approved accounting definition; collected principal is not automatically revenue |
| Customer growth | Net active Customer additions over a defined period |
| Collection completion | Due Occurrences with recorded terminal outcome ÷ due Occurrences |
| Collector productivity | Completed assigned Occurrences, amount, timeliness, and quality guardrails; never a single coercive ranking |
| Outstanding amount | Approved domain calculation at a stated freshness/cutoff |
| Sync-adjusted freshness | Latest source-event time included in the aggregate |

Every dashboard shows timezone, calculation version, last refresh, source, and
whether unsynchronized mobile activity may change the result. Financial totals
are never approximated from sampled telemetry.

## 7. Structured Logging Standard

### 7.1 Log envelope

Every operational log is one structured event with:

| Field | Rule |
|---|---|
| `timestamp` | RFC 3339 UTC with sufficient precision |
| `severity_text`, `severity_number` | Stable mapped level |
| `event.name` | Stable dotted allowlisted code |
| `message` | Short non-sensitive description; not the query key |
| `service.name`, `service.version`, `environment` | Resource identity |
| `trace_id`, `span_id`, `request_id` | Correlation when available |
| `route`, `method`, `status_code`, `duration_ms` | HTTP fields using route template |
| `operation`, `outcome`, `reason_code` | Bounded domain/technical result |
| `business_surrogate`, `actor_surrogate` | Restricted structured metadata only when necessary |
| `error.type`, `error.code`, `stacktrace` | Sanitized exception details |
| `cloud.region`, `instance` | Runtime context |

Loki index labels are limited to stable, low-cardinality values such as
environment, service, region, and bounded severity. Trace, request, user,
Business, device, record, IP, path value, and exception message are structured
metadata or fields, never Loki labels.

### 7.2 Levels

| Level | Use | Examples |
|---|---|---|
| DEBUG | Temporary development detail disabled in production by default | Control-flow diagnostic with no sensitive state |
| INFO | Expected lifecycle or meaningful successful event | Startup, deployment version, sync batch completed |
| WARNING | Recoverable abnormal condition or approaching limit | Retry, degraded dependency, pool above warning threshold |
| ERROR | Request/job failed or invariant safely rejected | Unhandled request exception, permanent job failure |
| CRITICAL | Service/data/security integrity at immediate risk | Cross-tenant condition, audit outage, database unavailable |

Expected validation failures are normally INFO with a counter, not ERROR.
Authentication denial may be INFO/WARNING operationally and separately become a
security event based on pattern. Logging the same exception at every layer is
prohibited; the handling boundary owns the error log, while spans record causal
status.

### 7.3 Required event coverage

| Domain | Required events |
|---|---|
| Authentication | Login/refresh/logout outcome, lockout, revocation, token reuse indication; never credentials/tokens |
| API | Request completion, safe validation reason, authorization result, rate limit, dependency failure |
| Database | Pool wait, timeout, deadlock, migration, failover, slow fingerprint; never bind values |
| Sync | Start/end, batch size bucket, accepted/rejected/conflict/retry counts, cursor age, reconciliation |
| Payment/Collection | Accepted, idempotent replay, void/Adjustment, invariant failure; no raw amount in general logs |
| Security | Privilege, tenant denial, device trust, WAF, export, secret/key, integrity and audit-pipeline events |
| Admin | Role, configuration, export, approval, disable, session, and sensitive-record actions |
| Delivery | Build/deploy/migrate/rollback, artifact digest, approver reference |
| Backup/restore | Start/result, recovery point, integrity verification, achieved RPO/RTO |

Security-relevant events also follow the append-only audit contract in
`06_SECURITY_ARCHITECTURE.md`; an operational log does not replace an Audit Log.

### 7.4 Prohibited data

Do not log:

- passwords, OTPs, access/refresh tokens, cookies, API keys, secret headers, or
  cryptographic material;
- customer names, phone numbers, addresses, notes, document contents, or raw
  document URLs;
- full request/response/sync bodies;
- raw payment descriptions, bank references, or monetary payloads;
- SQL bind values or unredacted query text;
- device serial, IMEI, advertising ID, clipboard, or screenshot content;
- precise location unless an approved feature and security standard require it.

Redaction occurs in the application before export and again at the Collector.
Redaction rules have automated canary tests. A telemetry leak is a security
incident and triggers deletion/containment where technically and legally
possible.

### 7.5 Retention and access

| Class | Searchable retention | Archive | Access |
|---|---:|---:|---|
| Development debug | 3–7 days | None | Engineering |
| Production operational | 30 days initially | Up to 90 days when justified | On-call/Engineering by role |
| Error/trace evidence | 30–90 days by volume and incident need | Incident-specific legal hold | Engineering/SRE |
| Security and Audit Log | At least 365 days per security standard | Longer immutable retention when approved | Security and restricted auditors |
| Business analytics | Per approved analytics/privacy policy | Governed separately | Authorized business roles |

Access to production telemetry is SSO/MFA protected, least-privilege, and
audited. Support sees curated views and searches by safe request/support
reference, not unrestricted raw logs.

## 8. Distributed Tracing

### 8.1 Propagation

- Use W3C Trace Context across Flutter, edge when supported, API, workers, and
  approved dependencies.
- The API starts a trusted server span from validated incoming context and
  generates a new request ID.
- Async jobs propagate trace context in allowlisted headers/metadata.
- PostgreSQL, Redis/Valkey, object, and outbound HTTP spans capture operation,
  normalized target, duration, and outcome without statements, keys, object
  names, or payloads.
- Sentry transactions include the same release/environment and correlate with
  backend trace/request identifiers where supported.

### 8.2 Trace flows

```mermaid
sequenceDiagram
    participant F as Flutter
    participant Q as Local DB / Sync Queue
    participant E as Edge
    participant A as FastAPI
    participant R as Redis/Valkey
    participant P as PostgreSQL
    participant W as Worker

    F->>Q: Commit local Collection
    Note over F,Q: Local operation span ends after durable commit
    F->>E: Upload bounded sync batch with trace context
    E->>A: Forward validated context + request ID
    A->>R: Rate/idempotency coordination
    R-->>A: Bounded outcome
    A->>P: Validate and commit transaction
    P-->>A: Commit result
    A-->>F: Accepted/rejected/conflict results
    A->>W: Enqueue follow-up with linked context
    W->>P: Reconciliation/change-feed work
    Note over F,W: Sync trace links to local operation; it does not remain open while offline
```

An offline operation may wait hours or days. Do not keep one trace open across
that interval. End the local trace at durable commit; start a new sync trace and
link it using the opaque mutation/sync operation context.

Required spans:

- mobile app launch and core screen/action spans;
- local database query/commit and sync queue operation;
- HTTP client/server;
- authentication, authorization, validation, idempotency;
- repository/service operation;
- PostgreSQL transaction/query fingerprint;
- Redis operation family;
- object upload/download metadata operation;
- worker queue wait and execution;
- external notification/email/push call;
- report aggregate/export.

### 8.3 Sampling

Initial trace policy:

- 100% of errors, critical security-safe traces, failed syncs, conflicts,
  timeouts, and transactions exceeding the slow threshold;
- 100% of synthetic checks and canary deployments;
- 10% head sample of normal production requests during initial tuning;
- lower healthy sample rates for very high-volume endpoints after evidence;
- tail sampling at the Collector to retain errors, rare operations, and slow
  traces;
- deterministic sampling so a trace is coherent across services;
- no sampling for metrics used to calculate SLOs.

Sampling rates are environment-, service-, operation-, and release-aware but
never customer-specific. Rate changes are versioned, cost-reviewed, and
validated for bias. Trace storage budget alerts before dropping priority data.

## 9. Events

Events mark discrete changes that explain time-series changes:

- application release, feature flag, configuration, infrastructure, schema, and
  scaling changes;
- cloud/provider incident and maintenance;
- backup/restore and failover;
- certificate/key/secret rotation;
- incident declaration, mitigation, recovery, and resolution;
- business calendar boundary and aggregate refresh;
- mobile release-channel rollout and halt;
- monitoring rule, dashboard, silence, and sampling-policy change.

Deployment and configuration events appear as Grafana annotations and Sentry
releases. Event sources are authenticated and immutable enough for incident
reconstruction. Manual annotations include actor, time, reason, affected
services, change/PR, and rollback link.

## 10. Health Checks and Synthetic Monitoring

| Check | Meaning | Dependency behavior | Exposure |
|---|---|---|---|
| `/health/live` | Process event loop/runtime is alive | No database/cache/network calls | Load balancer; minimal response |
| `/health/ready` | Instance can accept normal traffic | Required startup/config and critical dependencies within a tight timeout | Load balancer/internal |
| Database health | Connection and trivial read on expected primary/replica role | Isolated timeout; no heavy query | Internal telemetry only |
| Redis health | Connection, role, and bounded command | Degraded cache may not fail whole API readiness if safe | Internal telemetry only |
| Storage health | Credentials/path and safe metadata operation | Scheduled, not every liveness probe | Internal telemetry only |
| API synthetic | Auth-safe read and contract validation | Dedicated synthetic identity/tenant | External multi-location |
| Website synthetic | DNS, TLS, page, key asset, and content marker | No form submission | External multi-location |
| Admin synthetic | Login page/static shell and safe authenticated read | Dedicated restricted identity | External/private location |

Rules:

- health responses reveal no versions, topology, credentials, query errors, or
  sensitive dependency details publicly;
- liveness never fails because PostgreSQL is temporarily slow;
- readiness prevents traffic to an instance that cannot safely serve;
- checks have jitter and tight budgets so they do not cause a dependency storm;
- synthetic identities cannot access real tenants or mutate financial data;
- certificate checks monitor expiry, chain, hostname, and TLS policy;
- DNS is tested through public resolvers;
- backups are monitored by completion and restore verification, not a file's
  existence.

## 11. Dashboard Specifications

Every dashboard includes owner, purpose, audience, default time range, timezone,
data freshness, source, variable cardinality limits, release annotations,
documentation link, and last review date. Red/green colors are never the only
meaning carrier.

### 11.1 Executive

Audience: founders, Product, Operations leadership.

- SLO attainment and error budget;
- active businesses/users and supported app-version adoption;
- Collections today, pending, completion, collected amount, and freshness;
- sync success/freshness and crash-free sessions;
- customer growth and high-level collector productivity;
- incidents, customer impact duration, and status;
- backup/restore readiness;
- monthly infrastructure and observability cost.

No infrastructure noise or customer-level drill-down appears by default.

### 11.2 Operations

- edge/API traffic, latency, errors, saturation, and target health;
- API/worker replicas, restarts, deployments, and rollback;
- sync throughput, backlog age, rejection/conflict/retry, reconnect pressure;
- PostgreSQL connections, latency, locks, replication, WAL, storage, backup;
- Redis memory, latency, evictions, clients, replication, queue;
- infrastructure CPU, memory, disk, network, LB, object storage;
- certificate/DNS, provider status, and external synthetics;
- active alerts, silences, recent changes, and capacity forecasts.

This is the primary on-call dashboard.

### 11.3 Developers

- service RED metrics by route template and release;
- exception groups, stack traces, affected releases/platforms;
- trace waterfall and dependency contribution;
- validation/authorization/retry reason codes;
- database fingerprints and pool wait;
- cache hit/miss and outbound dependency health;
- mobile launch, screen/action, local DB, crash/ANR by release;
- deployment comparison before/after.

### 11.4 Support

- public service status and known incidents;
- request ID / safe support reference lookup;
- app version/channel support status;
- sync state distribution, oldest backlog, common rejection reason;
- notification delivery and account-session health in curated form;
- last successful aggregate/data freshness;
- approved user-facing remediation.

Support cannot query arbitrary raw customer logs, traces, or financial values.

### 11.5 Security

- authentication outcome, lockout, token reuse, device trust;
- authorization and tenant-boundary denials;
- WAF/rate/bot/origin events;
- privileged/Admin actions, exports, role and policy changes;
- secret/key/IAM/DNS/backup/logging changes;
- audit ingestion/immutability and clock health;
- suspicious geography/device/session patterns;
- security-alert disposition and response SLA.

### 11.6 Business Analytics

- Collections, pending, completion, collected amount, outstanding and trend;
- Customer growth/activation/retention;
- collector workload, timeliness, outcome completeness, and quality guardrails;
- branch/business comparisons only within authorized scope;
- timezone, calculation version, data freshness, and unsynced caveat;
- reconciliation status and report-source agreement.

Grafana may present protected aggregates, but a dedicated analytics/reporting
system becomes preferable for large, customer-level exploration.

## 12. Alert Design

### 12.1 Severity and response

| Severity | Meaning | Notification | Acknowledge | Update cadence |
|---|---|---|---:|---:|
| SEV-1 Critical | Data integrity/security breach or broad production outage | Immediate page to primary/secondary and Incident Commander | 5 minutes | 15 minutes |
| SEV-2 High | Major degradation, redundancy lost with customer impact, recovery risk | Immediate page to owning team | 10 minutes | 30 minutes |
| SEV-3 Medium | Limited impact or likely future failure | Urgent ticket/business-hours notification | 4 business hours | Daily |
| SEV-4 Low | Trend, hygiene, optimization | Backlog | 5 business days | As agreed |

Response targets are operational objectives, not contractual promises.

### 12.2 Alert matrix

Initial thresholds require production tuning and must use sustained windows:

| Alert | Trigger | Severity | First response |
|---|---|---:|---|
| External service down | Two independent locations fail API/website for 2 minutes | SEV-1/2 | Confirm edge/origin, declare impact, route/rollback |
| API targets unavailable | Ready targets below production minimum for 2 minutes | SEV-1 | Stop deployment, restore known-good capacity |
| Fast error-budget burn | 14.4× burn over 1 hour and 5-minute confirmation | SEV-1/2 | Identify route/release/dependency, mitigate |
| API server-error rate | 5xx above 2% for 5 minutes with minimum traffic | SEV-2 | Compare release, traces, database, dependencies |
| Slow API | p95 above 500 ms for normal commands for 10 minutes | SEV-2/3 | Isolate route and dependency contribution |
| High CPU | Above 85% for 15 minutes plus latency/saturation, or above 95% for 5 minutes | SEV-2/3 | Scale safely, check runaway work/release |
| High memory | Above 90% or OOM/restart detected | SEV-2 | Preserve profile/evidence, replace/rollback |
| Disk risk | Above 80% or less than 14 days forecast; 90% immediate | SEV-3/2 | Expand/clean by policy, protect database |
| Database unavailable | Primary/connection checks fail for 1 minute | SEV-1 | Initiate managed failover/database runbook |
| Database saturation | Connections above 70% usable for 10 minutes or pool wait breaches budget | SEV-2 | Limit pools/workload; do not blindly add API |
| Replication lag | Above 30 seconds for 5 minutes; above 5 minutes immediate | SEV-2/1 | Protect RPO, inspect network/WAL/standby |
| Lock/deadlock | Blocking lock above 30 seconds or deadlock spike | SEV-2 | Identify fingerprint/release, cancel safely |
| Backup failed/stale | WAL gap, failed scheduled backup, or recovery point older than 5 minutes | SEV-1/2 | Preserve primary, restore backup path |
| Restore test overdue/failed | Monthly restore missing or validation failure | SEV-2 | Block risky releases, repair and retest |
| Redis unavailable | All endpoints fail or failover unsuccessful for 1 minute | SEV-2 | Enter safe degraded mode/fail over |
| Redis memory/eviction | Above 80% for 10 minutes or any unexpected eviction | SEV-2 | Stop key growth, scale/separate workload |
| Queue/sync backlog | Oldest eligible mutation above 5 minutes for 10 minutes | SEV-2 | Scale within DB limits, inspect rejection/dependency |
| Sync success low | Below 99% eligible success for 15 minutes with sample floor | SEV-2 | Split network/auth/validation/server/conflict causes |
| Reconnect storm | Resume rate or queue admission exceeds tested envelope | SEV-2 | Shape traffic, add bounded workers, protect DB |
| Duplicate/reconciliation | Any confirmed duplicate financial effect or reconciliation invariant failure | SEV-1 | Stop affected writes, preserve evidence |
| Certificate expiry | Less than 30 days warning, 14 days high, 7 days critical | SEV-3/2/1 | Renew and validate chain/hostname |
| DNS/TLS failure | Multi-location resolution/handshake failure for 2 minutes | SEV-1/2 | Provider/Cloudflare runbook |
| Object storage failure | Error above 2% for 5 minutes or required replication/versioning disabled | SEV-2 | Degrade uploads safely, protect metadata |
| Mobile crash regression | Crash-free sessions below 99.5% or release is materially worse with sample floor | SEV-2 | Halt staged rollout, feature contain, release fix |
| Website Web Vital | 75th percentile LCP/INP/CLS breaches approved threshold for 30 minutes | SEV-3 | Compare page/release/CDN/third party |
| Security critical | Tenant leak, token reuse/signing anomaly, audit gap, privileged compromise | SEV-1 | Security incident runbook |
| Telemetry pipeline loss | Collector drops priority data, scrape/rule failures, or audit gap | SEV-1/2 | Restore pipeline; use independent evidence |
| Alert delivery failure | End-to-end synthetic alert not acknowledged by integration | SEV-2 | Use fallback route and repair |

Alerts include service, environment, severity, impact summary, observed value,
threshold/window, start time, dashboard, trace/log query, recent release/change,
runbook, owner, and deduplication key. They do not include tokens, customer
details, or raw financial data.

### 12.3 Noise control

- Alert on symptoms/SLO burn before causes; cause alerts enrich the incident.
- Group by incident/service, not instance, unless one instance requires action.
- Inhibit child symptoms during a confirmed upstream outage.
- Require minimum traffic/sample sizes for ratios.
- Use `for` and recovery windows to prevent flapping.
- Maintenance silences are scoped, approved, time-limited, and audited.
- No permanent silence; recurring noise requires rule or system repair.
- Review paging precision, missed incidents, and unactionable alerts monthly.
- Exercise one synthetic page through every routing path at least monthly.

## 13. Incident Response Playbook

### 13.1 Alert flow

```mermaid
flowchart LR
    DET["Metric, log, trace, Sentry,\nsecurity, or synthetic detection"] --> ROUTE["Group, inhibit, enrich,\nroute by service + severity"]
    ROUTE --> ACK{"Acknowledged\nwithin target?"}
    ACK -->|"No"| ESC["Escalate to secondary,\nIncident Commander, leadership"]
    ACK -->|"Yes"| TRI["Validate impact and telemetry\nassign severity"]
    TRI --> CON["Contain\nrollback, failover, rate shape,\nstop unsafe writes"]
    CON --> REC["Recover and validate\nuser + data + security signals"]
    REC --> COM["Communicate status\nand known limitations"]
    COM --> RES["Resolve after observation window"]
    RES --> PM["Blameless postmortem\nactions, owners, dates"]
    PM --> VERIFY["Verify actions and detection improvements"]
```

### 13.2 Roles

| Role | Responsibility |
|---|---|
| Incident Commander | Severity, priorities, decisions, cadence, handoffs |
| Operations Lead | Infrastructure, traffic, capacity, recovery actions |
| Application Lead | Release, service, trace, safe rollback/forward fix |
| Database/Data Lead | Integrity, failover, query, reconciliation, restore |
| Security Lead | Compromise, evidence, containment, notification obligations |
| Communications Lead | Internal, status page, customer/support updates |
| Scribe | UTC timeline, hypotheses, decisions, commands, evidence |

One person does not hold Incident Commander and hands-on lead roles during a
SEV-1 when staffing permits.

### 13.3 Response sequence

1. Acknowledge and open an incident record.
2. Validate whether the alert is real using an independent signal.
3. State user/data/security impact and assign severity.
4. Freeze unsafe deployments and preserve logs, traces, audit, and release
   evidence.
5. Establish command roles and communication channel.
6. Form a bounded hypothesis from recent changes and correlated telemetry.
7. Choose the safest reversible mitigation: route, scale, shed non-critical
   load, rollback compatible artifact, fail over, revoke, or stop affected
   writes.
8. Validate recovery with synthetics, real-user indicators, data invariants,
   sync backlog, and security signals.
9. Maintain updates at the severity cadence.
10. Resolve only after an observation window and restored redundancy.
11. Record actual impact, SLI/SLA effect, RPO/RTO, and remaining risk.
12. Complete review and track actions to verification.

During an incident, dashboards support decisions; they do not authorize
destructive database commands. PITR, credential rotation, data correction, and
traffic bypass follow their dedicated runbooks.

### 13.4 Escalation

- Unacknowledged SEV-1 pages secondary on-call after 5 minutes and Incident
  Commander/engineering leadership immediately thereafter.
- Security or privacy indicators contact Security regardless of service impact.
- Data integrity indicators contact Database/Data and Product owners.
- Provider incidents open a vendor support case at the contracted severity.
- Legal/privacy/customer notification is decided by authorized leadership and
  counsel, not an engineer acting alone.
- Prolonged incidents use scheduled handoffs with a written state summary.

### 13.5 Postmortem template

Every SEV-1/2 and any important near miss records:

1. title, date, severity, owners, services, status;
2. executive summary in plain language;
3. user, business, data, security, and financial impact;
4. start, detection, acknowledgement, mitigation, recovery, and end times;
5. SLI/SLO/SLA and error-budget impact;
6. detection source and why earlier detection did or did not occur;
7. detailed UTC timeline with changes and decisions;
8. technical root cause;
9. contributing conditions and failed/absent defenses;
10. what worked and what complicated recovery;
11. five-whys or equivalent systemic analysis;
12. corrective actions with priority, owner, due date, verification, and
    prevention/detection/mitigation classification;
13. telemetry, runbook, test, capacity, and documentation improvements;
14. customer/status communications;
15. linked dashboards, sanitized queries, traces, deploys, PRs, and evidence.

The review is blameless but accountable. “Human error” is not a sufficient root
cause. Actions are not complete until their effectiveness is verified.

### 13.6 SLA/SLO reporting

Monthly reporting includes:

- SLI formula, data source, exclusions, missing-data treatment, and sample size;
- achieved availability/latency and error-budget consumed;
- incident count, customer impact minutes, MTTD, MTTA, mitigation, and recovery;
- backup/restore RPO/RTO evidence;
- crash-free and sync objectives;
- data-quality/security incidents separately from availability;
- planned maintenance and approved exclusions;
- instrumentation changes that affect comparability.

Public SLA calculation must be reviewed by Product, Legal, and SRE. Monitoring
gaps count as bad or unknown according to the approved policy; they are never
silently considered good.

## 14. Ownership and Governance

Each service has:

- an owning team and on-call rotation;
- service catalogue entry and dependency map;
- approved SLIs/SLOs and tier;
- dashboard, alerts, runbooks, and escalation;
- telemetry schema and data classification;
- capacity and observability budget;
- last exercise/review date.

Pull-request quality gates for observable changes:

- new critical workflow defines metrics, logs, traces, and failure alerts;
- metric/label cardinality and privacy are reviewed;
- dashboard and runbook change accompanies a new page;
- alert rule tests and syntax checks pass;
- telemetry redaction tests pass;
- deployment emits release annotations;
- removed telemetry has a deprecation window and dashboard/alert migration;
- generated load confirms instrumentation overhead stays within budget.

An observability ADR is required before changing the trace store, long-term
metrics backend, production sampling policy, security-log retention, customer
data fields, managed versus self-hosted stack, or public SLO/SLA.

## 15. Retention, Capacity, Cost, and Resilience

### 15.1 Capacity controls

- Set ingestion, active-series, label, stream, log-line, trace, query, and tenant
  limits.
- Track daily bytes, series, streams, spans, query latency, storage, and cost by
  service/environment.
- Reject or drop by documented priority, never silently.
- Preserve critical audit/security events and SLO metrics before DEBUG logs or
  healthy traces.
- Use recording rules and downsampling/remote storage only after measured need.
- Separate production from non-production quotas.
- Alert at 70% budget and block uncontrolled cardinality at the gateway.

### 15.2 Failure behavior

- Application requests and mobile local writes continue if observability export
  fails.
- Producers use bounded non-blocking queues and circuit breaking.
- Collector backpressure cannot exhaust application memory or disk.
- Loss of the primary monitoring region triggers the independent uptime and
  security paths.
- Monitoring configuration, dashboards, rules, and runbooks are backed up and
  restorable.
- Critical alerts have at least two notification paths.
- A quarterly game day disables one telemetry backend and proves graceful
  degradation and alert continuity.

### 15.3 Cost policy

Observability cost is reviewed per active business, API request, retained GB,
metric series, and trace span. Cost reduction order:

1. remove forbidden or unused data;
2. reduce label cardinality and duplicate instrumentation;
3. aggregate metrics and tune histogram buckets;
4. lower routine log verbosity;
5. shorten low-value retention;
6. apply representative trace sampling;
7. archive rather than delete required evidence.

Security, audit, SLO metrics, and rare failure traces are not sampled away to
meet an arbitrary bill.

## 16. Rollout Roadmap

### Phase 0 — Contract and ownership

- approve this standard, service catalogue, owners, severity model, and SLOs;
- freeze telemetry field/metric naming and prohibited-data rules;
- define Sentry projects and environments;
- define dashboards and runbooks before production.

### Phase 1 — MVP visibility

- Sentry for Flutter, FastAPI, Admin, and Website with releases and redaction;
- structured JSON application logs;
- provider metrics and independent uptime;
- API, PostgreSQL, Redis, sync, backup, certificate, and deployment alerts;
- Executive, Operations, Developer, and Support dashboards;
- on-call routing and incident exercises.

### Phase 2 — Unified telemetry

- OpenTelemetry SDKs and redundant Collector gateways;
- Prometheus, Grafana, Loki, and Tempo or approved trace backend;
- trace/log/request correlation;
- SLO recording rules and multi-window burn alerts;
- infrastructure/exporter coverage;
- dashboards and alert rules as reviewed artifacts.

### Phase 3 — Scale and intelligence

- highly available observability storage and long-term metrics where justified;
- tail sampling and adaptive cost controls;
- protected business aggregate/analytics store;
- anomaly detection only after stable baselines and actionable ownership;
- cross-region monitoring recovery;
- automated release comparison and progressive-delivery gates.

Machine-learning anomaly alerts supplement explicit SLOs and invariants; they
do not page humans until precision and response actions are proven.

## 17. Monitoring Readiness Checklist

### Signals and correlation

- [ ] Every production service emits metrics, structured logs, traces, and change events.
- [ ] Release, environment, service, request, and trace correlation works end to end.
- [ ] Offline local commit and later synchronization use linked, bounded traces.
- [ ] Business totals come from authoritative records, not sampled telemetry.
- [ ] Missing telemetry and Collector drops alert independently.
- [ ] Clocks and mobile receipt/event time behavior are monitored.

### Privacy and security

- [ ] No forbidden secrets, personal data, raw financial payloads, or documents appear in telemetry.
- [ ] Prometheus and Loki labels are bounded and contain no entity/request/trace identifiers.
- [ ] Application and Collector redaction tests pass.
- [ ] Telemetry access uses SSO, MFA, least privilege, and audit.
- [ ] Security/Audit Logs reach an independent immutable sink.
- [ ] Retention and deletion are approved by data class.

### Metrics and dashboards

- [ ] API, mobile, sync, PostgreSQL, Redis, web, infrastructure, backup, delivery, and observability KPIs exist.
- [ ] Metric type, unit, owner, labels, cardinality, and definition are documented.
- [ ] SLO/error-budget recording rules are tested.
- [ ] Executive, Operations, Developer, Support, Security, and Business dashboards are reviewed.
- [ ] Dashboards show data source, freshness, timezone, release annotations, and owner.
- [ ] Financial dashboards show calculation version and unsynchronized-data caveat.

### Alerts and health

- [ ] Every required alert in the matrix has a tested rule and owned runbook.
- [ ] Pages include impact, threshold/window, evidence, owner, and recent change.
- [ ] Grouping, inhibition, recovery windows, and minimum samples control noise.
- [ ] Liveness and readiness have distinct behavior.
- [ ] Database, Redis, object, API, DNS/TLS, and external synthetics are active.
- [ ] End-to-end notification tests exercise primary and fallback routes.
- [ ] Silences are scoped, approved, expiring, and audited.

### Incidents and resilience

- [ ] On-call schedule, secondary, Incident Commander, Security, and provider contacts are current.
- [ ] SEV-1/2 response and communication targets are exercised.
- [ ] Postmortem actions have owner, date, and effectiveness verification.
- [ ] Monitoring configuration and data recovery are tested.
- [ ] Observability-backend failure cannot block user work.
- [ ] Monthly SLO and quarterly observability reviews are scheduled.

## 18. Official References

Current product behavior and guidance must be rechecked during implementation:

- [OpenTelemetry semantic conventions](https://opentelemetry.io/docs/concepts/semantic-conventions/)
- [OpenTelemetry Collector deployment patterns](https://opentelemetry.io/docs/collector/deploy/)
- [OpenTelemetry sampling](https://opentelemetry.io/docs/concepts/sampling/)
- [OpenTelemetry baggage security considerations](https://opentelemetry.io/docs/concepts/signals/baggage/)
- [Prometheus instrumentation practices](https://prometheus.io/docs/practices/instrumentation/)
- [Prometheus alerting rules](https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/)
- [Prometheus recording rules](https://prometheus.io/docs/prometheus/latest/configuration/recording_rules/)
- [Grafana Loki label best practices](https://grafana.com/docs/loki/latest/get-started/labels/bp-labels/)
- [Grafana Loki structured metadata](https://grafana.com/docs/loki/latest/get-started/labels/structured-metadata/)
- [Sentry Flutter documentation](https://docs.sentry.io/platforms/dart/guides/flutter/)

## 19. Approval

Version 1.0 is approved as the monitoring and observability planning baseline.
Production launch remains blocked until ownership, SLO measurements, privacy
tests, critical dashboards, the complete initial alert matrix, independent
synthetics, backup monitoring, on-call routing, and an incident exercise are
demonstrated.
