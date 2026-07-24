# Vasool OS Production Infrastructure and Deployment Architecture

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Approved architecture baseline |
| Owner | Vasool OS Platform Engineering |
| Last updated | 2026-07-24 |
| Next review | 2026-10-24 |
| Applies to | Flutter distribution, FastAPI API, PostgreSQL, Redis/Valkey, Admin Panel, Marketing Website, object storage, edge, networking, monitoring, and backup |
| Related standards | `06_SECURITY_ARCHITECTURE.md`, `13_DEPLOYMENT.md` |

This document is the infrastructure source of truth for deploying and operating
Vasool OS. It defines the target state and decision gates; it does not provision
resources or authorize a production launch. The CI/CD controls, artifact
promotion, migration discipline, and release rollback process in
`13_DEPLOYMENT.md` remain authoritative. If an older or alternate DevOps
document exists, this document governs runtime topology and the approved
CI/CD document governs software delivery.

## 1. Executive Decision

### 1.1 MVP recommendation

Use **DigitalOcean Bangalore with Cloudflare** for the first production
deployment:

- two independently scheduled FastAPI instances across separate failure
  domains where the selected service supports them;
- DigitalOcean Load Balancer or App Platform ingress;
- managed PostgreSQL with a standby node and point-in-time recovery;
- managed Valkey, the Redis-compatible service, on private networking;
- Spaces for documents, reports, and non-database backups;
- Cloudflare for authoritative DNS, WAF, DDoS protection, CDN, and TLS;
- Sentry plus provider metrics and an independent uptime service.

This is the best default for an India-focused MVP because it combines an India
region, predictable managed services, a small operational surface, and a
straightforward path to multiple API instances. A low-cost single virtual
machine is acceptable for development, never for a production service claiming
99.9% availability.

### 1.2 Enterprise recommendation

Use **AWS Asia Pacific (Mumbai or Hyderabad)** when enterprise requirements,
governance, regional resilience, service breadth, or workload scale justify the
additional cost and complexity:

- ECS on Fargate for stateless services initially;
- Application Load Balancer across at least two Availability Zones;
- RDS for PostgreSQL Multi-AZ, with read replicas when measured;
- ElastiCache for Valkey/Redis;
- S3 with versioning, lifecycle rules, and cross-region backup replication;
- Secrets Manager, KMS, CloudWatch, CloudTrail, GuardDuty, WAF, and Systems
  Manager;
- EKS only after a Kubernetes adoption gate is met.

AWS has two India regions with three Availability Zones each. Mumbai is the
default until latency, service availability, residency, and recovery analysis
selects otherwise.

### 1.3 Cost-optimized alternative

Hetzner Cloud is the lowest-compute-cost option considered, but its current
regions closest to India are in Singapore and it does not provide a managed
PostgreSQL service comparable to the recommended providers. Use it only when:

- the data-location assessment accepts the region;
- the team can operate PostgreSQL high availability, patching, backups,
  failover, and restore exercises;
- the total cost includes that engineering duty, not only the server invoice;
- a tested managed-database or cross-provider connectivity design is approved.

Hetzner is suitable for non-production workloads and for a mature
operations-led cost optimization. It is not the default MVP recommendation for
a financial-record system with a 99.9% objective.

## 2. Objectives, SLOs, and Constraints

The platform must:

- serve at least 100,000 customers and millions of collection records;
- preserve offline-created financial records through reliable synchronization;
- scale API capacity horizontally without moving authoritative state into an
  application container;
- survive the loss of one application instance without interruption;
- isolate development, staging, and production;
- encrypt data in transit and at rest;
- support rolling or blue/green deployment and deterministic rollback;
- keep customer documents and generated reports outside container filesystems;
- provide tested backup and disaster-recovery procedures;
- remain portable between cloud providers through containers, standard
  PostgreSQL, S3-compatible object APIs, and explicit configuration.

Initial production objectives, pending business approval, are:

| Indicator | Objective |
|---|---|
| API availability | 99.9% per calendar month, excluding approved maintenance |
| Website availability | 99.9% per calendar month |
| Admin availability | 99.5% per calendar month |
| API latency | p95 under 500 ms for normal online commands; endpoint budgets may be stricter |
| Error rate | Under 1% server errors over 5 minutes, excluding rejected invalid requests |
| Database recovery point objective | 5 minutes or less |
| Database recovery time objective | 60 minutes or less |
| Object recovery point objective | 24 hours for accidental deletion; new objects remain protected immediately by versioning |
| Regional disaster recovery time | 4 hours during MVP; 60 minutes after enterprise warm-standby adoption |
| Local mobile writes | Must not wait for cloud availability |

The monthly error budget for 99.9% is approximately 43 minutes. Planned changes
still consume operational risk and should be tracked even when excluded from a
contractual SLA.

## 3. Architecture Principles

1. **Cloud is the synchronization authority, not the field-write dependency.**
   The mobile app commits locally first and synchronizes safely.
2. **Stateless compute, external state.** API instances hold no unique session,
   queue, document, or report state on local disk.
3. **Managed stateful services first.** PostgreSQL, cache, object storage,
   certificates, and secret custody use managed services unless an approved ADR
   proves a better total outcome.
4. **Multi-instance before Kubernetes.** Horizontal availability does not
   require a cluster orchestrator.
5. **Private by default.** Databases, cache, internal workers, and management
   endpoints have no public ingress.
6. **One source of truth per datum.** PostgreSQL owns transactional truth;
   Redis/Valkey is disposable coordination and cache state.
7. **Immutable delivery.** A verified image or static artifact is promoted by
   digest; servers are replaced, not hand-edited.
8. **Failure is bounded.** Timeouts, connection pools, retries with jitter,
   circuit breaking, idempotency, and queue limits prevent cascades.
9. **Recovery is demonstrated.** A backup is not accepted until an automated or
   witnessed restore proves it usable.
10. **Measure before scaling.** Capacity actions follow service-level signals
    and database evidence, not only CPU.
11. **Portability is intentional, not absolute.** Standard data protocols are
    portable; provider-native security, observability, and HA are used where
    they materially reduce risk.
12. **Infrastructure changes require review.** Major decisions require an ADR,
    security review, cost impact, rollback plan, and owner.

## 4. Cloud-Agnostic Logical Architecture

```mermaid
flowchart TB
    U["Mobile, admin, and website users"] --> EDGE["Cloudflare edge\nDNS, CDN, WAF, DDoS, TLS"]
    EDGE --> PUB["Public cloud load balancer\nhealth-aware, TLS to origin"]

    subgraph PUBLIC["Public ingress tier"]
        PUB --> RP["Reverse proxy / managed ingress\nhost and path routing"]
        RP --> WEB["Marketing website\nstatic CDN origin or SSR replicas"]
        RP --> ADM["Admin Panel\nstatic origin or SSR replicas"]
    end

    subgraph PRIVATE_APP["Private application tier — at least two failure domains"]
        RP --> API1["FastAPI replica A"]
        RP --> API2["FastAPI replica B"]
        API1 --> WORK["Background sync/report workers"]
        API2 --> WORK
    end

    subgraph PRIVATE_DATA["Private data tier"]
        API1 --> DB["PostgreSQL primary + standby\nPITR and encrypted storage"]
        API2 --> DB
        WORK --> DB
        API1 --> CACHE["Redis/Valkey HA\ncache, locks, rate coordination"]
        API2 --> CACHE
        WORK --> CACHE
    end

    API1 --> OBJ["Private object storage\ndocuments, reports, exports"]
    API2 --> OBJ
    WORK --> OBJ
    WEB --> CDNOBJ["Public static asset storage"]

    DB --> BAK["Independent encrypted backup vault\nversioned, immutable, cross-region/account"]
    OBJ --> BAK
    PRIVATE_APP --> OBS["Metrics, logs, traces, errors, uptime"]
    PRIVATE_DATA --> OBS
    EDGE --> OBS
    CICD["GitHub Actions\nOIDC + protected environments"] --> REG["OCI/static artifact registry"]
    REG --> PRIVATE_APP
    REG --> PUBLIC
```

No edge, proxy, or cache layer is permitted to cache authenticated tenant API
responses unless a dedicated design proves tenant-safe cache keys, invalidation,
and privacy.

## 5. Network Architecture

```mermaid
flowchart LR
    INTERNET["Internet"] --> CF["Cloudflare\nWAF + DDoS + TLS"]
    CF -->|"Only approved origin traffic"| LB["Public load balancer\n443"]

    subgraph VPC["Production VPC / virtual network"]
        subgraph ING["Public ingress subnets — AZ A/B"]
            LB
        end
        subgraph APP["Private application subnets — AZ A/B"]
            APIA["API/worker A"]
            APIB["API/worker B"]
        end
        subgraph DATA["Isolated data subnets — AZ A/B"]
            PG["PostgreSQL HA"]
            RV["Redis/Valkey HA"]
        end
        LB --> APIA
        LB --> APIB
        APIA --> PG
        APIB --> PG
        APIA --> RV
        APIB --> RV
    end

    APIA --> NAT["Controlled egress / NAT"]
    APIB --> NAT
    NAT --> EXT["Approved email, push, object, and monitoring APIs"]
    OPS["SSO + MFA administrators"] --> ACCESS["Identity-aware access / SSM / bastion"]
    ACCESS --> APP
    ACCESS -. "time-bound DB tunnel" .-> DATA
```

### 5.1 Segmentation

| Zone | Public ingress | Permitted sources | Permitted destinations |
|---|---:|---|---|
| Edge | Yes | Internet | Public load balancer only |
| Load balancer | Yes, TCP 443 | Cloudflare egress or authenticated origin requests; monitored health probes | Approved web/API target groups |
| Application | No | Load balancer; approved internal service identities | Database, cache, object storage, secret manager, telemetry, controlled third parties |
| Data | No | Application security group/service identity; time-bound operator tunnel | Backup and monitoring endpoints only |
| Management | No general ingress | SSO/MFA identity-aware access | Explicit operational targets |
| Backup | No | Database/object backup identities | Immutable backup repository |

Security groups reference other security groups or service identities, not broad
CIDRs, where supported. Production SSH from the public internet is prohibited.
Prefer AWS Systems Manager, GCP IAP, Azure Bastion/Entra controls, or an
equivalent identity-aware access service. Break-glass access is time-bound,
approved, logged, and reviewed.

### 5.2 DNS, TLS, and routes

| Host | Edge behavior | Origin | Notes |
|---|---|---|---|
| `www.vasool.example` | CDN cache for versioned static assets | Website static bucket or SSR pool | HTML uses short safe cache policy; hashed assets are immutable |
| `vasool.example` | Redirect or serve canonical site | Website | One canonical hostname |
| `api.vasool.example` | WAF, DDoS, API rate controls; no default response caching | API ingress | `/api/v1/*`, `/health/live`, `/health/ready` |
| `admin.vasool.example` | WAF, strict bot rules, optional identity-aware access | Admin static/SSR pool | Application JWT/RBAC remains mandatory |
| `assets.vasool.example` | Public cache only for approved public assets | Public asset bucket | Never customer documents |

Use Cloudflare **Full (strict)** TLS and TLS 1.3. TLS 1.2 is permitted only by
the documented compatibility exception in `06_SECURITY_ARCHITECTURE.md`. Enable
HSTS after rollout validation, automate certificate renewal, and use
Authenticated Origin Pulls or a provider-equivalent origin identity. Origin
firewalls accept only Cloudflare/provider health traffic and the approved
emergency path. Never use Flexible TLS.

Nginx or managed ingress must:

- route by an allowlisted hostname and reject unknown hosts;
- pass an authenticated client IP chain only from trusted proxies;
- set request/body/header size limits by route;
- use explicit upstream connect, read, and write timeouts;
- disable directory listing and unnecessary server-version disclosure;
- emit request IDs and structured access logs without tokens or sensitive
  bodies;
- add HSTS, content-type protection, referrer, permissions, frame, and
  content-security policies appropriate to each surface;
- drain traffic before process termination;
- expose liveness separately from dependency-aware readiness.

## 6. Environment Topology

| Concern | Development | Staging | Production |
|---|---|---|---|
| Account/project | Developer-local or shared dev only | Dedicated non-production account/project | Dedicated production account/project |
| Compute | Local Docker Compose and Flutter tools | Minimum two app replicas for HA rehearsal when budget permits | Minimum two app replicas across failure domains |
| Database | Local disposable PostgreSQL | Dedicated managed PostgreSQL; synthetic/anonymized data | Managed PostgreSQL HA with PITR |
| Cache | Local Redis/Valkey | Dedicated non-production instance | Managed HA Redis/Valkey |
| Objects | Local emulator or dev bucket | Dedicated staging buckets | Dedicated production buckets by data class |
| Secrets | Local ignored environment file or dev secret store | Staging-only secret store | Production secret store, separate keys and approvers |
| DNS | `localhost` or dev subdomain | `*.staging.vasool.example` | Production hosts |
| Edge | Optional local proxy | Cloudflare staging zone/subdomains with safe rules | Cloudflare production zone, WAF, DDoS, AOP |
| Data | Generated fixtures | Synthetic or irreversibly anonymized | Real tenant data |
| Deployment | Developer controlled | Automatic immutable promotion from `main` | Approved digest promotion |
| Rollback | Rebuild/reset | Previous image/config; data may be reset | Previous image/config or forward recovery; never blind schema rollback |

No credential, database, bucket, encryption key, API token, device registration,
analytics property, payment integration, email identity, or queue is shared
between staging and production. Cloud accounts/projects should also be
separated to make policy errors harder to propagate.

Ephemeral pull-request environments may use per-PR namespaces and databases but
must expire automatically, contain no production secrets, and enforce cost
limits.

## 7. Component Architecture

### 7.1 Flutter mobile application

The Flutter app is distributed through Google Play internal, beta, and
production tracks. iOS distribution is future-ready. Runtime API base URLs,
certificate trust policy, feature flags, and analytics environments are
build-channel controlled and cannot be changed to production by a user.

The app remains usable during API, edge, or regional outages. Local writes use
stable client-generated identifiers and idempotency keys. Synchronization uses
bounded batches, cursors, tombstones, optimistic concurrency, exponential
backoff with jitter, and an explicit conflict state. Infrastructure capacity
must protect sync endpoints against reconnect storms after outages.

### 7.2 FastAPI API and workers

- Run at least two API replicas.
- Use one worker model per measured CPU/memory profile; do not multiply process
  workers and containers without accounting for database connections.
- Use async database and HTTP clients with bounded pools.
- Store JWT/session authority, idempotency results, and durable jobs in
  authoritative storage, not process memory.
- Separate long reports, exports, notifications, document processing, and large
  sync jobs into workers.
- Configure graceful `SIGTERM`: stop accepting new requests, finish bounded
  work, return jobs to the queue safely, and close pools before the deployment
  termination deadline.
- Liveness indicates process health; readiness validates startup and the
  ability to serve without creating a dependency cascade.
- Autoscaling always retains the production minimum replica count.

Where a durable task broker is required, adopt a managed message service or a
documented Redis-backed queue with persistence and at-least-once semantics.
Handlers must be idempotent. Redis cache availability must not decide whether a
committed collection exists.

### 7.3 Admin Panel

Prefer a static SPA distributed from private object storage through the CDN
when its authentication and routing model permits. If Next.js SSR is approved,
run at least two stateless replicas behind the ingress. Admin traffic has
stricter WAF and rate controls, but server-side RBAC remains the authority.

The Admin Panel specification exists before implementation; infrastructure is
not provisioned merely to reserve it.

### 7.4 Marketing Website

Use static generation and CDN delivery for all content that does not require
runtime rendering. Dynamic demo requests go to a narrow API endpoint with bot
protection, rate limits, validation, consent records, and queueing. A website
origin failure should not remove already cached public content.

### 7.5 PostgreSQL

PostgreSQL is the system of record.

- Use a supported managed major version and test upgrades before support expiry.
- Encrypt storage, backups, and connections.
- Place primary and synchronous standby in different failure domains.
- Enable continuous WAL archiving/PITR plus scheduled logical exports.
- Use transaction-pooling PgBouncer when connection demand justifies it;
  confirm compatibility with session features.
- Reserve database connections for migrations, monitoring, and emergency
  access. Application pools collectively target no more than 70% of usable
  connections.
- Use statement and lock timeouts; monitor slow queries, deadlocks, bloat,
  checkpoints, replica lag, IOPS, and storage growth.
- Use online, backward-compatible expand/migrate/contract migrations.
- Never run Alembic concurrently from every API replica.

Initial reporting uses indexed transactional queries, incremental aggregates,
and materialized summaries. Add a read replica only when query evidence shows
read pressure that cannot be fixed safely. At high volume, partition
append-heavy collections, transactions, sync events, and audit logs by time,
with tenant-aware indexes and retention. Sharding is a last resort after
partitioning, archiving, query optimization, and vertical scaling.

### 7.6 Redis/Valkey

Redis/Valkey may hold:

- bounded caches;
- rate-limit counters;
- distributed locks with expiry and fencing where correctness matters;
- short-lived coordination;
- a documented job queue.

It must not be the only copy of collections, customer changes, audit events,
refresh-token revocation, or money-related state. Use private networking, TLS,
authentication, encryption at rest, high availability, key namespaces, TTLs,
memory limits, and `noeviction` for correctness-sensitive instances. Separate a
cache that may evict from a durable queue if their failure policies conflict.

### 7.7 Object storage

| Bucket/class | Access | Protection | Lifecycle |
|---|---|---|---|
| Customer documents | Private; short-lived signed URLs after authorization | Encryption, versioning, malware/content validation, tenant metadata | Retain by legal/product policy; archive old versions |
| Generated reports/exports | Private; short-lived signed URLs | Encryption, creator/tenant audit, non-guessable keys | Expire exports after an approved period |
| Public website assets | Public only through CDN/origin identity | Immutable hashed names | Retain current releases; expire unreachable versions |
| Application logs/archives | Restricted service and audit access | Encryption, integrity controls | Hot search then archive/delete by log class |
| Database/object backups | Separate project/account and region | Separate KMS key, immutability/object lock, versioning | Tiered retention below |

Use random object identifiers rather than customer names or phone numbers in
keys. Store object metadata and authorization in PostgreSQL. Block bucket-wide
public access except the deliberately public asset origin. Scan uploaded content
and verify type by content, not filename. Local container disk is temporary
scratch space only.

## 8. Production Deployment Topology

### 8.1 Minimum acceptable production

- Cloudflare edge;
- one regional managed load balancer;
- two API replicas across separate hosts/failure domains;
- managed PostgreSQL primary and standby;
- managed Redis/Valkey with automatic failover, or a documented temporary
  degraded-cache plan;
- private object storage;
- independent backup copy;
- centralized monitoring, security logging, and uptime checks;
- immutable artifact deployment and automated health rollback.

This topology tolerates one application-node failure. It does not tolerate a
full regional failure without restore/failover time.

### 8.2 Enterprise regional topology

- at least two Availability Zones;
- application replicas and ingress targets in each;
- PostgreSQL Multi-AZ with synchronous standby;
- cache replicas across zones;
- zonally redundant load balancer;
- NAT/egress resilience across zones where needed;
- object storage with provider durability controls;
- warm recovery capacity in a second India region where residency and services
  allow it;
- replicated backups and infrastructure definitions in the recovery region.

Multi-region active-active database writes are not an initial design. They add
conflict, consistency, and operational complexity to a financial ledger.
Enterprise regional disaster recovery uses a single write region and a warm
standby or restore target until an ADR proves otherwise.

## 9. Provider Reference Mappings

| Capability | AWS | Google Cloud | Microsoft Azure | DigitalOcean | Hetzner |
|---|---|---|---|---|---|
| India/nearest region | Mumbai or Hyderabad | Mumbai or Delhi | Central, South, or West India | Bangalore | Singapore |
| Containers | ECS Fargate; EKS later | Cloud Run; GKE later | Container Apps; AKS later | App Platform; DOKS later | Cloud servers; self-managed orchestrator |
| Load balancing | ALB | Global/Regional External Application Load Balancer | Application Gateway or Front Door origin | Load Balancer/App Platform ingress | Load Balancer |
| PostgreSQL | RDS PostgreSQL Multi-AZ | Cloud SQL PostgreSQL regional HA | PostgreSQL Flexible Server zone-redundant HA | Managed PostgreSQL HA | Self-managed or external managed service |
| Redis-compatible | ElastiCache for Valkey/Redis | Memorystore | Azure Managed Redis | Managed Valkey | Self-managed |
| Objects | S3 | Cloud Storage | Blob Storage | Spaces | S3-compatible Object Storage |
| Secrets/keys | Secrets Manager, KMS | Secret Manager, Cloud KMS | Key Vault | External vault or encrypted app secrets | External vault/encrypted secrets |
| Observability | CloudWatch, CloudTrail, X-Ray | Cloud Monitoring, Logging, Trace, Audit Logs | Azure Monitor, Application Insights, Activity Logs | Monitoring, logs plus external APM | Metrics plus external observability |
| Private network | VPC, private subnets/endpoints | VPC, Private Service Connect | VNet, private endpoints | VPC/private database trust | Networks |
| Best fit | Enterprise default | Serverless/container alternative | Microsoft-centered enterprise | Recommended MVP | Operations-led lowest compute cost |

Every provider selection must confirm current regional availability for every
required managed service; a provider region does not imply every product is
available there.

### 9.1 AWS example

Use one production account per environment within an AWS Organization. In
Mumbai:

1. Cloudflare sends authenticated origin traffic to an internet-facing ALB.
2. The ALB targets ECS Fargate services in private subnets across at least two
   AZs.
3. RDS PostgreSQL Multi-AZ and ElastiCache use isolated data subnets.
4. S3 uses gateway endpoints; Secrets Manager and ECR use private endpoints
   where cost-effective.
5. NAT egress is restricted and monitored.
6. CloudWatch, CloudTrail, GuardDuty, Config, WAF, KMS, and AWS Backup supply
   control-plane evidence.
7. A recovery account/region holds encrypted backup copies and deployable
   Terraform state.

Use Graviton where the dependency stack is compatible. Fargate Spot is suitable
for interruptible workers, never the only API or migration capacity.

### 9.2 Google Cloud example

Use separate projects under one organization:

- Cloud Run with minimum instances and regional redundancy for API/SSR, or
  regional GKE only after the adoption gate;
- an external application load balancer with serverless or managed-instance
  backends;
- Cloud SQL for PostgreSQL regional HA through private IP;
- Memorystore on private service access;
- Cloud Storage buckets with uniform access, versioning, retention, and
  cross-region backup policy;
- Secret Manager, Cloud KMS, Cloud Armor, Cloud Logging/Monitoring, Audit Logs,
  and Workload Identity Federation.

Cloud Run's local filesystem is disposable; reports and documents go directly
to Cloud Storage. Configure minimum instances to satisfy predictable latency
and availability rather than relying entirely on scale-to-zero.

### 9.3 Azure example

Use separate subscriptions or tightly isolated resource groups:

- Azure Container Apps environments distributed according to regional support,
  or AKS after the adoption gate;
- Front Door/WAF at global entry with Application Gateway or managed ingress;
- Azure Database for PostgreSQL Flexible Server with zone-redundant HA;
- Azure Managed Redis;
- Blob Storage with private endpoints, versioning, soft delete, and immutable
  backup containers;
- Key Vault, managed identities, Defender for Cloud, Azure Monitor,
  Application Insights, and Activity Logs.

Entra ID groups govern human access. Workloads use managed identities rather
than stored cloud credentials.

### 9.4 DigitalOcean example

Two valid MVP compute patterns are:

**Managed-first:** App Platform runs at least two API instances with health
checks and rolling deployment. It connects to managed PostgreSQL and Valkey,
with Spaces for objects. Confirm private connectivity and instance placement
against the exact Bangalore product plan before launch.

**Control-first:** two Droplets behind a regional Load Balancer, each running an
immutable container release on hardened Ubuntu. Managed PostgreSQL and Valkey
remain external. Use Cloud Firewalls, VPC networking, auto security updates,
and replacement-based deployments.

Managed-first reduces host operations. Control-first gives more predictable
placement, Nginx control, and cost at the price of patching and instance
automation. A single Droplet running API, PostgreSQL, Redis, Nginx, and files is
development-only.

### 9.5 Hetzner example

Use at least three cloud servers across available location failure domains when
possible: two application nodes and one operational node, with a Load Balancer
and private Network. Store public/static objects in Object Storage. For
PostgreSQL choose either:

- an approved third-party managed service over a secured, latency-tested
  connection; or
- a three-node PostgreSQL/consensus topology operated by experienced staff,
  with an independent backup target.

This design requires on-call database expertise, automated OS/database
patching, failover fencing, monitoring, and quarterly recovery exercises.
Provider server availability alone is not an application SLA.

## 10. Capacity Model

These are engineering planning scenarios, not sales forecasts. They assume
roughly 200 customers per business and high collection history retention.
Actual sizing must use production telemetry, query profiles, document size, sync
batch behavior, and geographic traffic.

| Scenario | Businesses | Customers | New collection/payment rows per year | Peak API load | PostgreSQL working set | Object storage | Searchable logs/month |
|---|---:|---:|---:|---:|---:|---:|---:|
| MVP | 100 | 20,000 | 1 million | 25–50 RPS | 50–100 GB | 100 GB | 50 GB |
| Growth | 1,000 | 200,000 | 10 million | 150–300 RPS | 250–500 GB | 1 TB | 250 GB |
| Scale | 10,000 | 2 million | 100 million | 1,000–2,000 RPS | 2–5 TB | 10 TB | 1 TB |

The stated product target of 100,000 customers and millions of collection rows
falls between MVP and Growth. A normalized, indexed PostgreSQL schema should
support it comfortably when slow-query, connection, vacuum, and storage
behavior are actively managed.

### 10.1 Initial resource envelope

| Tier | API/worker starting point | PostgreSQL starting point | Redis/Valkey | Notes |
|---|---|---|---|---|
| MVP | 2 × 2 vCPU / 4 GB API; 1 small worker | HA, 2–4 vCPU / 8–16 GB, SSD | HA, 1–2 GB | Load test before launch |
| Growth | 4–8 × 2–4 vCPU / 4–8 GB; separate worker pool | HA, 8–16 vCPU / 32–64 GB; optional read replica | HA, 4–16 GB | PgBouncer and aggregate reports |
| Scale | Autoscaled 10+ replicas; dedicated sync/report workers | HA, 32+ vCPU / 128+ GB or measured equivalent; replicas/partitioning | HA/cluster, workload separated | Capacity reservation and regional DR |

These are starting envelopes, not purchase instructions. Managed database
classes differ significantly in IOPS, memory, failover, backup, and network
performance.

## 11. Scaling Strategy and Triggers

Changes are made after a sustained 10–15 minute signal, correlated with
latency/error/queue behavior, unless an incident demands immediate action.

| Layer | Scale signal | First response | Later response |
|---|---|---|---|
| API | CPU above 60%, memory above 70%, p95 budget breach, or request concurrency saturation | Add replicas; inspect slow endpoints and downstream latency | Larger instances, separate services only for proven boundaries |
| Sync workers | Queue age/depth misses synchronization objective | Add workers within DB limits; shape reconnect traffic | Partition queues by tenant/work type |
| Database compute | CPU above 65%, I/O or commit latency rising, cache hit decline | Query/index analysis, pool control, vacuum tuning | Scale class, then read replicas/partitioning |
| Database storage | 70% allocated or forecast under 60 days | Increase storage and archive safely | Partition and tier historical data |
| Database connections | 70% of usable limit | Reduce per-process pools, add PgBouncer | Increase instance only with workload evidence |
| Redis/Valkey | Memory above 65%, p99 latency rising, any unexpected eviction | Fix TTL/key growth and increase memory | Separate cache/queue; cluster/shard |
| Website/Admin | CDN miss latency, SSR concurrency or origin CPU | Increase cache effectiveness or replicas | Regional origins only when traffic proves need |
| Objects/CDN | Egress cost, origin request rate, upload latency | Cache safe public content, lifecycle, multipart/direct upload | Regional buckets/acceleration after residency review |

Autoscaling bounds protect the database:

`maximum API replicas × pool size + worker pools + reserved operations`
must stay below the application connection allocation. Scaling compute without
this constraint can turn a traffic spike into a database outage.

Scale-in drains requests and jobs, preserves minimum HA replicas, and is slower
than scale-out. Never scale the API to zero in production.

## 12. Cost Plan

### 12.1 Assumptions

The following are directional monthly planning ranges in USD using public list
pricing available in July 2026:

- India or nearest practical region;
- production only, with HA application and database;
- moderate outbound traffic and no unusually large customer documents;
- managed database/cache where available;
- Cloudflare, monitoring, logs, and backup included as ranges;
- taxes, premium support, engineering labor, mobile-store fees, third-party
  messaging, email, maps, payment services, and one-time migrations excluded;
- no promotional credits or committed-use discounts.

Before purchasing, Platform Engineering must use the selected provider's
calculator with measured storage, IOPS, egress, log ingestion, backup, and
support assumptions. Log volume and cross-region egress can dominate the bill.

### 12.2 Monthly budget ranges

| Cost class | MVP: 100 businesses | Growth: 1,000 | Scale: 10,000 |
|---|---:|---:|---:|
| API, workers, load balancing | $80–180 | $250–700 | $1,500–5,000 |
| PostgreSQL HA | $80–200 | $400–1,200 | $2,500–7,000 |
| Redis/Valkey HA | $30–90 | $100–350 | $500–1,800 |
| Object storage and CDN/egress | $10–50 | $80–350 | $500–2,500 |
| Monitoring, logs, error tracking | $20–100 | $200–800 | $1,000–3,500 |
| Backups, WAF, secrets, security | $30–120 | $150–450 | $700–2,200 |
| **Planning total** | **$250–740/month** | **$1,180–3,850/month** | **$6,700–22,000/month** |

At current public entry pricing, DigitalOcean Basic Droplets include examples
around $24/month for 2 vCPU/4 GB and $48/month for 4 vCPU/8 GB; App Platform,
managed PostgreSQL HA, load balancing, and Spaces are additional. Entry prices
are useful anchors, not a production quote.

### 12.3 Provider cost posture

| Provider | Expected posture | Cost warning |
|---|---|---|
| DigitalOcean | Predictable MVP managed-services bill | Verify HA node, storage, backup, monitoring, and egress line items |
| Hetzner | Lowest raw compute/storage invoice | Add database/on-call engineering, external services, region latency, and operational risk |
| AWS | Broadest enterprise controls and India-region depth | NAT, logs, inter-AZ traffic, snapshots, WAF, and support can surprise |
| Google Cloud | Strong managed/serverless option | Minimum instances, Cloud SQL HA, logs, and egress require calculator modeling |
| Azure | Strong Microsoft identity/governance integration | Front Door, logs, private networking, support, and HA database tiers add cost |

### 12.4 Cost optimization

- Start with two right-sized API replicas, not many idle microservices.
- Use static generation and CDN caching for public web content.
- Keep authenticated API responses out of shared caches.
- Set log sampling, redaction, indexes, retention, and archive by value.
- Apply object lifecycle policies and expire generated exports.
- Use database reserved/committed capacity only after stable utilization.
- Use spot/preemptible compute only for interruptible, retry-safe workers.
- Prefer provider private endpoints after comparing their fixed cost with NAT
  and egress.
- Schedule non-production capacity down when unused, while preserving required
  data services and backups.
- Enforce budgets, anomaly alerts, cost tags, and per-environment dashboards.
- Review the top ten cost contributors monthly.

## 13. Backup, Restore, and Disaster Recovery

### 13.1 Backup policy

| Data | Method | Frequency/RPO | Retention | Independent copy |
|---|---|---|---|---|
| PostgreSQL | Continuous WAL/PITR plus encrypted base backups | Continuous; RPO ≤5 minutes | 35 days PITR | Daily copy to separate account/project; weekly cross-region |
| PostgreSQL logical export | Schema-aware encrypted dump | Daily after integrity check | 35 daily, 12 weekly, 12 monthly | Separate backup vault |
| Object storage | Versioning, soft delete/object lock, inventory | Immediate version protection; daily inventory | Current + prior versions per data policy; backups 35 days/12 months | Cross-region/account replication or daily copy |
| Infrastructure definitions | Protected Git, state versioning, state backup | Every change | Indefinite release history | Separate protected state backup |
| Secrets/keys | Provider-managed recovery and documented escrow for root recovery | On rotation/change | Per security policy | Never plaintext; recovery access separately controlled |
| Audit/security logs | Append-only export | Near-real-time | Minimum 1 year or approved compliance period | Restricted log archive |

Backups use a separate identity and encryption key from production runtime.
Production delete credentials cannot delete immutable recovery copies. Backup
failures page the on-call owner.

### 13.2 Restore verification

- Daily jobs verify backup completion, size, checksum, encryption, and expected
  WAL continuity.
- Monthly, restore PostgreSQL into an isolated environment and run schema,
  row-count, referential, and application smoke checks.
- Quarterly, restore database and objects together to prove metadata/object
  consistency and measure RPO/RTO.
- Annually, exercise a regional disaster with executive, security, operations,
  backend, mobile, support, and communications participants.
- Destroy test restores securely after evidence is retained.

### 13.3 Disaster recovery sequence

1. Incident Commander declares the failure class and freezes unsafe deployment.
2. Confirm whether the primary region can recover within the objective.
3. Preserve logs, database state, and evidence before destructive action.
4. Select the newest verified recovery point consistent with transaction
   integrity.
5. Provision the reviewed infrastructure in the recovery region/account.
6. Restore PostgreSQL, object metadata, objects, secrets references, and
   configuration.
7. Run migrations only to the artifact-compatible schema.
8. Validate tenant isolation, row/object counts, auth, collection write/read,
   sync idempotency, and audit continuity.
9. Change origin routing with a controlled low TTL; Cloudflare remains the
   public entry.
10. Monitor reconnect/sync load and progressively restore capacity.
11. Communicate achieved RPO, known gaps, and user action.
12. Plan failback as a separate reviewed change.

### 13.4 Failure objectives

| Failure | Target response |
|---|---|
| One API instance | Automatic load-balancer removal; no user-visible outage |
| One Availability Zone | Remaining zone serves; restore redundancy urgently |
| Database primary | Managed standby promotion; target within 15 minutes |
| Cache | Degrade safely or fail over; no committed records lost |
| Accidental database change | PITR to verified point; RPO ≤5 minutes, RTO ≤60 minutes |
| Object deletion | Restore prior version; target within 4 hours |
| Full region | MVP restore target ≤4 hours; enterprise warm standby ≤60 minutes |
| Cloudflare/control-plane outage | Provider emergency route only under runbook; never bypass application security |
| Compromised credentials | Revoke, rotate, isolate, audit, and restore trusted configuration |

RTO starts when the incident is declared and recovery is authorized. RPO is
measured from the last confirmed durable transaction, not the backup job label.

## 14. Infrastructure Security Standard

### 14.1 Edge and network

- Cloudflare WAF uses managed rules plus tested API/admin-specific rules.
- DDoS protection and rate limits distinguish login, refresh, demo, export,
  upload, and sync operations.
- TLS is enforced end to end; origin certificates are validated.
- Databases and cache have no public IP or public firewall rule.
- Egress is allowlisted where practical and monitored for anomalies.
- IPv4 and IPv6 policies are equivalent.
- Network flow logs are enabled and retained by risk.

### 14.2 Identity and secrets

- Human access uses SSO, phishing-resistant MFA where available, least
  privilege, separate admin identities, and quarterly access review.
- GitHub Actions uses OIDC workload federation, not permanent cloud keys.
- Workloads use managed identities/service accounts.
- Secrets live in a managed secret store, are encrypted with managed KMS keys,
  rotate on schedule and incident, and never appear in images, Git, logs, shell
  history, or client applications.
- Production access is just-in-time and audited; break-glass accounts are
  monitored and tested.
- Root/owner credentials have hardware-protected MFA and sealed recovery.

### 14.3 Hosts, containers, and supply chain

- Use minimal pinned base images, non-root processes, read-only filesystems where
  possible, dropped Linux capabilities, resource limits, and no privileged
  containers.
- Patch critical host/runtime vulnerabilities within the security SLA.
- CI produces SBOMs, scans dependencies/images/IaC/secrets, and records
  provenance.
- Deploy by immutable digest; production cannot pull mutable `latest`.
- Registries use retention, immutability for releases, malware scanning, and
  least-privilege pull identities.
- Disable password SSH, direct root login, and unused services.

### 14.4 Data protection

- PostgreSQL, object storage, cache, disks, backups, and logs are encrypted at
  rest and in transit.
- Keys are separated by environment and data class when risk justifies it.
- Row-level tenant controls are enforced in application/repository policy and
  evaluated for PostgreSQL RLS as defense in depth.
- Sensitive fields are excluded or tokenized in telemetry.
- Non-production never receives raw production data.
- Data retention, export, and deletion are explicit auditable workflows.

### 14.5 Security monitoring

Alert on:

- repeated or distributed authentication failure;
- impossible travel, new privileged devices, and unusual session creation;
- WAF blocks, origin bypass attempts, and rate-limit anomalies;
- changes to IAM, DNS, WAF, KMS, secrets, backups, logging, and public access;
- database privilege/schema changes outside the approved pipeline;
- backup deletion or immutability changes;
- unusual exports, document downloads, tenant-crossing access, and collection
  modifications;
- container drift, unexpected processes, or outbound destinations.

## 15. Observability and Operations

### 15.1 Required telemetry

| Signal | Minimum coverage |
|---|---|
| Metrics | Golden signals by endpoint/service; database/cache pools; queue depth/age; sync throughput/conflicts; object errors; backup age |
| Logs | Structured request ID, deployment version, service, safe tenant surrogate, status, duration; no tokens or financial payloads |
| Traces | Sampled API-to-database/cache/object/worker paths, with higher capture on errors |
| Error tracking | Release-tagged backend, Admin, Website, and Flutter errors |
| Uptime | Independent probes from multiple locations for website, API liveness, readiness-safe synthetic flow |
| Audit | Cloud control plane, production access, deployments, migrations, backup/restore, security policy changes |

Dashboards show SLO attainment, error-budget burn, release markers, capacity,
cost, sync backlog, database health, and backup freshness. Alerts must be
actionable, owned, severity-classified, linked to a runbook, deduplicated, and
tested.

### 15.2 Operational cadence

| Frequency | Activity |
|---|---|
| Continuous | Health, SLO, security, backup, certificate, queue, and capacity monitoring |
| Daily | Backup review, critical alerts, failed syncs, security events, cost anomaly |
| Weekly | Capacity trend, dependency/host patch review, error budget, slow queries |
| Monthly | Restore test, access review delta, cost optimization, vulnerability SLA, certificate/domain checks |
| Quarterly | DR/tabletop exercise, permissions review, scaling/load test, architecture and vendor-risk review |
| Annually | Regional recovery exercise, penetration test, SLA/RPO/RTO approval, vendor exit rehearsal |

Required runbooks include API overload, reconnect storm, database failover,
storage exhaustion, connection exhaustion, Redis failure, bad deployment,
migration failure, object corruption, certificate/DNS failure, compromised
identity, backup failure, and region loss.

## 16. Deployment and Rollback

`13_DEPLOYMENT.md` defines the detailed delivery process. Runtime infrastructure
must provide:

- separate migration jobs with advisory locking;
- backward-compatible schema changes;
- startup, liveness, readiness, and post-deployment smoke checks;
- rolling deployment with capacity above the minimum during replacement, or
  blue/green pools with a controlled traffic switch;
- connection and request draining;
- automatic stop/rollback on error rate, latency, readiness, or business-safe
  synthetic failure;
- previous immutable artifacts and configuration references;
- release markers in logs, metrics, and error tracking.

Application rollback never blindly reverses a database migration. Expand and
contract changes allow old and new applications to coexist; irreversible data
repair uses an approved forward-recovery plan.

## 17. Kubernetes-Ready Migration Roadmap

Kubernetes is not a prerequisite for horizontal scale. Adopt it only when at
least two of these are sustained and the team can own 24×7 operations:

- more than approximately 15 independently deployed runtime workloads;
- deployment frequency or service ownership makes the simpler platform a
  bottleneck;
- required scheduling, policy, service mesh, or multi-tenant isolation is not
  available economically on the current platform;
- predictable utilization makes cluster economics favorable;
- a platform team has named ownership, on-call, security, and upgrade capacity.

### Phase 0 — Portable managed runtime

- OCI images, non-root runtime, external state, environment configuration;
- health endpoints, metrics, structured logs, graceful termination;
- no unique local disk;
- managed PostgreSQL/cache/object storage;
- Terraform module boundaries independent of the compute runtime.

### Phase 1 — Infrastructure as code

- provider account/project bootstrap;
- network, IAM, KMS, registry, runtime, data services, buckets, monitoring,
  budgets, and backup policy in reviewed Terraform;
- remote encrypted state with locking, versioning, and break-glass recovery;
- plan on PR, approved apply through protected environments;
- policy and drift detection.

### Phase 2 — Managed Kubernetes pilot

- non-production managed Kubernetes only;
- GitOps or controlled Helm/Kustomize release, workload identity, network
  policy, Pod Security, secrets integration, autoscaling, disruption budgets,
  ingress, observability, and cost allocation;
- restore, node/zone failure, upgrade, and rollback exercises;
- compare reliability and total cost with the existing platform for two
  quarters.

### Phase 3 — Production migration

- managed service only: EKS, GKE, AKS, or DOKS;
- database/cache remain provider-managed outside the cluster;
- deploy shadow workloads, then canary traffic;
- retain the prior runtime until recovery and cost gates pass;
- no multi-cloud Kubernetes abstraction unless a contractual requirement
  justifies the operational cost.

## 18. Cloud and Vendor Migration Strategy

Portability controls:

- PostgreSQL schema and migrations avoid provider-only extensions unless an ADR
  documents the exit plan;
- objects use a versioned internal storage interface and portable metadata;
- Redis/Valkey keys and semantics are documented;
- containers build from source through reproducible CI;
- DNS and public TLS remain separable from the origin provider;
- secrets reference logical names rather than hard-coded provider paths in
  application code;
- Terraform separates platform-neutral inputs from provider modules;
- quarterly backups include a documented export usable outside the primary
  provider.

A provider exit rehearsal restores a representative database and objects into a
second provider, runs compatibility checks, measures transfer time/egress cost,
and updates the runbook. Portability does not mean live multi-cloud operation.

## 19. Architecture Decision Records Required

Create and approve an ADR before:

- selecting the first production provider and region;
- choosing App Platform/Droplets/Fargate/Cloud Run/Container Apps;
- selecting Redis versus Valkey and any durable queue;
- changing database HA, partitioning, extension, or replication strategy;
- enabling PostgreSQL RLS;
- adopting an object-retention or legal-hold policy;
- changing Cloudflare/origin trust or API cache behavior;
- adding a second region or provider;
- adopting Terraform state/storage layout;
- adopting Kubernetes;
- changing SLO, RPO, RTO, or backup retention;
- accepting a single point of failure.

Each ADR includes context, alternatives, decision, security/data-residency
impact, cost, failure modes, rollback/exit, validation evidence, owner, and
review date.

## 20. Production Readiness Checklist

### Infrastructure

- [ ] Provider, region, data residency, support, and exit plan are approved.
- [ ] Production has separate account/project, network, keys, secrets, and data.
- [ ] At least two API instances run in separate failure domains.
- [ ] Load balancer health, draining, and capacity are tested.
- [ ] Database HA failover and PITR are tested.
- [ ] Cache failure cannot lose committed financial records.
- [ ] Customer files never rely on local container disk.
- [ ] Object access, versioning, lifecycle, malware validation, and recovery are tested.
- [ ] Capacity load test covers peak traffic and post-outage sync storms.
- [ ] Budgets and cost anomaly alerts are active.

### Network and security

- [ ] Cloudflare uses Full (strict), WAF, DDoS controls, safe cache rules, and authenticated/protected origins.
- [ ] Database/cache are private and public bucket access is blocked by default.
- [ ] Human access uses SSO, MFA, least privilege, and audited time bounds.
- [ ] Workloads and CI use short-lived identities.
- [ ] Secrets, disks, database, cache, objects, backups, and logs are encrypted.
- [ ] Images are scanned, pinned by digest, non-root, and provenance/SBOM recorded.
- [ ] Security logs and high-risk control-plane alerts reach an independent sink.
- [ ] Penetration testing and incident-response gates are complete.

### Reliability and recovery

- [ ] SLOs and alert burn rates have named owners and runbooks.
- [ ] Independent uptime checks cover API and website.
- [ ] Every backup class has recent success evidence.
- [ ] A complete isolated restore meets approved RPO/RTO.
- [ ] Region, database, DNS, credential, and bad-release runbooks are exercised.
- [ ] Deployment rollback and database forward recovery are rehearsed.
- [ ] On-call schedule, severity model, escalation, and status communications are ready.

### Operations

- [ ] Dashboards cover traffic, latency, errors, saturation, sync, data, backups, security, releases, and cost.
- [ ] Logs/traces are redacted and retention is approved.
- [ ] Patch and vulnerability SLAs are assigned.
- [ ] Certificates, domains, quotas, storage, and provider support expiry are monitored.
- [ ] Quarterly access, capacity, cost, architecture, and vendor reviews are scheduled.
- [ ] Admin Panel and Website resources are created only when their applications are ready.

## 21. Official Provider References

Pricing and regional availability change. These sources must be rechecked during
provider selection and every material capacity review:

- [AWS Regions and Availability Zones](https://docs.aws.amazon.com/global-infrastructure/latest/regions/aws-regions.html)
- [AWS Fargate pricing](https://aws.amazon.com/fargate/pricing/)
- [Amazon RDS for PostgreSQL pricing](https://aws.amazon.com/rds/postgresql/pricing/)
- [Google Cloud locations](https://cloud.google.com/about/locations/)
- [Cloud Run overview](https://docs.cloud.google.com/run/docs/overview/what-is-cloud-run)
- [Cloud Run pricing](https://cloud.google.com/run/pricing)
- [Cloud SQL for PostgreSQL](https://cloud.google.com/sql/postgresql)
- [Cloud SQL pricing](https://cloud.google.com/sql/pricing/)
- [Azure global regions](https://azure.microsoft.com/en-us/explore/global-infrastructure/geographies/)
- [Azure Container Apps pricing](https://azure.microsoft.com/en-us/pricing/details/container-apps/)
- [DigitalOcean pricing](https://www.digitalocean.com/pricing)
- [DigitalOcean Droplet pricing](https://www.digitalocean.com/pricing/droplets)
- [DigitalOcean App Platform pricing](https://www.digitalocean.com/pricing/app-platform)
- [DigitalOcean Managed PostgreSQL pricing](https://docs.digitalocean.com/products/databases/postgresql/details/pricing/)
- [DigitalOcean Load Balancer pricing](https://docs.digitalocean.com/products/networking/load-balancers/details/pricing/)
- [DigitalOcean Managed Valkey security](https://docs.digitalocean.com/products/databases/valkey/how-to/secure/)
- [Hetzner Cloud server overview](https://docs.hetzner.com/cloud/servers/overview/)
- [Hetzner Object Storage overview](https://docs.hetzner.com/storage/object-storage/overview/)
- [Hetzner Cloud SLA](https://www.hetzner.com/legal/cloud-server/)
- [Cloudflare Authenticated Origin Pulls](https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/explanation/)

## 22. Approval

This Version 1.0 architecture is approved as the planning baseline. Production
deployment remains blocked until the provider/region ADR, security review,
capacity test, cost approval, restore evidence, operational ownership, and every
applicable production-readiness gate are complete.
