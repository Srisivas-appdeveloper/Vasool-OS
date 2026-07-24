# Vasool OS Database Design

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Design ready for architecture review |
| Last updated | 2026-07-24 |
| Owner | Vasool OS Engineering |
| Database | PostgreSQL 16 or later |
| Reference DDL | `backend/database/vasool_os_schema.sql` |
| Next review | Before the first production migration |

This document is the canonical relational data design for Vasool OS. The SQL
file is a reviewable reference schema. It must be converted into small,
versioned Alembic migrations after the architecture decisions listed below are
approved; it is not an instruction to replace a live database in one operation.

## 1. Scope and Boundaries

The database supports multi-tenant recurring collection operations:

- identities, sessions, roles, and permissions;
- businesses, branches, employees, and customer assignments;
- customer profiles and supporting records;
- payment schedules, expected occurrences, and money received;
- adjustments, expenses, operational projections, and reporting snapshots;
- notifications, registered devices, offline synchronization, settings, and
  audit evidence.

Vasool OS is collection-management software, not lending software. The schema
does not calculate interest, originate or underwrite loans, assess credit,
manage collateral, apply lending penalties, or make lending decisions.
`collection_plans` is the physical table name for the canonical **Payment
Schedule** concept; it records an agreed recurring collection pattern, not a
credit agreement.

API payloads, service behavior, and user-interface implementation are outside
this document.

## 2. Data Principles

1. **Business data is tenant scoped.** Every operational row carries
   `business_id`; composite foreign keys prevent a child from referring to
   another business's record.
2. **Committed money history is preserved.** Collections are not edited to
   rewrite history. Corrections use `collection_adjustments`; voiding records
   the actor, time, and reason.
3. **The server is authoritative, but clients can write offline.** Clients
   generate identifiers and mutation IDs before synchronization. Server writes
   are idempotent.
4. **Expected and received money are separate.** `collection_schedule` holds
   an expected Occurrence. `collections` holds each receipt of money.
5. **Derived data is disposable.** Pending worklists and report tables are
   rebuildable projections. Collections, adjustments, and expenses remain the
   financial source of truth.
6. **Deletion is explicit.** Business records use `deleted_at` tombstones.
   Application code does not hard-delete ordinary operational data.
7. **Explanations accompany changes.** Audit entries and adjustment reasons
   make material state changes attributable and understandable.

## 3. Standards and Conventions

### 3.1 Identifiers

All primary keys use PostgreSQL `uuid`. Mobile clients should generate
time-ordered UUIDv7 identifiers; `gen_random_uuid()` is the safe server-side
fallback. The final UUID format must be accepted in an Architecture Decision
Record (ADR) before implementation because identifier order affects index
locality and offline interoperability.

`client_mutation_id` is a separate, stable UUID for an offline command. Retrying
the same command reuses it. A unique `(business_id, client_mutation_id)` key
prevents duplicate collections and expenses.

### 3.2 Time

- Timestamps are `timestamptz` and are stored in UTC.
- A business has an IANA time zone such as `Asia/Kolkata`.
- Financial facts also store `business_date`, derived once using that business
  time zone. Historical reports must not change if a business later changes its
  time zone.
- `created_at`, `updated_at`, and nullable `deleted_at` exist on every table.
  `set_record_metadata()` maintains update time and increments `row_version`.
- Calendar report keys use `date`, not timestamps.

### 3.3 Money

Money uses `numeric(16,2)` and an ISO 4217 uppercase `char(3)` currency code.
Floating-point types are prohibited. Arithmetic and equality checks occur in
the database's exact decimal representation. A plan, occurrence, collection,
expense, and report explicitly carry currency so later multi-currency support
does not require interpreting old rows against current settings.

### 3.4 Optimistic Concurrency and Soft Deletion

Every table has a positive `row_version`. A mutation updates a row only when
the supplied version matches; otherwise the service returns a conflict with
current server state. `deleted_at` is a synchronized tombstone and therefore
must be retained longer than the maximum supported offline interval.

Rows referenced by financial facts are normally restricted from hard deletion.
Some foreign keys use cascades only to support a separately authorized,
retention-aware tenant purge. Normal application deletion always sets
`deleted_at`.

### 3.5 Extensions and Naming

The schema uses:

- `pgcrypto` for server-side UUID fallback;
- `citext` for case-insensitive email and stable text keys;
- `pg_trgm` for indexed customer-name and phone search.

Names are lower-case `snake_case`; primary keys are `id`; foreign keys end in
`_id`. Check constraints enumerate finite states instead of PostgreSQL enums so
states can be expanded through an online migration.

## 4. Entity-Relationship Model

```mermaid
erDiagram
    USERS ||--o{ USER_ROLES : receives
    ROLES ||--o{ USER_ROLES : grants
    ROLES ||--o{ ROLE_PERMISSIONS : contains
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : authorizes
    USERS ||--o{ USER_SESSIONS : opens
    USER_SESSIONS ||--o{ REFRESH_TOKENS : rotates

    BUSINESSES ||--o{ BRANCHES : operates
    BUSINESSES ||--o{ EMPLOYEES : employs
    BUSINESSES ||--o{ CUSTOMERS : manages
    USERS ||--o{ EMPLOYEES : may_map_to
    EMPLOYEES ||--o{ ASSIGNMENTS : receives
    CUSTOMERS ||--o{ ASSIGNMENTS : assigned_by

    CUSTOMERS ||--o{ CUSTOMER_ADDRESSES : has
    CUSTOMERS ||--o{ CUSTOMER_CONTACTS : has
    CUSTOMERS ||--o{ CUSTOMER_NOTES : has
    CUSTOMERS ||--o{ CUSTOMER_DOCUMENTS : has

    CUSTOMERS ||--o{ COLLECTION_PLANS : follows
    COLLECTION_PLANS ||--o{ COLLECTION_SCHEDULE : generates
    COLLECTION_SCHEDULE ||--o{ COLLECTIONS : receives
    COLLECTIONS ||--o{ COLLECTION_ADJUSTMENTS : corrected_by
    COLLECTIONS ||--o{ PAYMENT_TRANSACTIONS : settled_through
    COLLECTION_SCHEDULE ||--o| PENDING_COLLECTIONS : projected_as

    BUSINESSES ||--o{ EXPENSES : records
    BUSINESSES ||--o{ DAILY_REPORTS : snapshots
    BUSINESSES ||--o{ MONTHLY_REPORTS : snapshots
    BUSINESSES ||--o{ YEARLY_REPORTS : snapshots

    USERS ||--o{ DEVICES : registers
    DEVICES ||--o{ SYNC_QUEUE : submits
    BUSINESSES ||--o{ SYNC_CHANGE_LOG : publishes
    DEVICES ||--o{ SYNC_CURSORS : acknowledges
    BUSINESSES ||--o{ AUDIT_LOGS : evidences
```

The diagram omits some optional branch, employee, user, notification, and
settings links for readability. The reference DDL is authoritative for exact
cardinality and delete behavior.

## 5. Table Catalog

### 5.1 Authentication and Authorization

| Table | Purpose and important rules |
|---|---|
| `users` | Global login identity. Email and phone are partial unique keys for active rows. Password hashes are stored; plaintext credentials never are. |
| `roles` | Global system roles or business-defined roles. Tenant role names are unique within a business. |
| `permissions` | Stable global permission catalog using unique machine-readable codes. |
| `role_permissions` | Many-to-many role-to-permission mapping with grant metadata. |
| `user_roles` | Assigns a role to a user within one business and optionally one branch. Date bounds allow temporary access. A constraint ensures tenant roles cannot cross businesses. |
| `user_sessions` | Server-side session state, absolute/idle expiry, revocation, IP and client context. A session may reference a registered device. |
| `refresh_tokens` | Stores only token hashes, never bearer tokens. Token-family, parent, replacement, expiry, rotation, and reuse-detection fields support secure rotation and family revocation. |

Access tokens remain short-lived and need not be persisted. A refresh-token
reuse event revokes the token family and related session.

### 5.2 Business and Workforce

| Table | Purpose and important rules |
|---|---|
| `businesses` | Tenant root, business code, display/legal name, time zone, default currency, and lifecycle status. |
| `branches` | Business locations with unique active branch code and optional contact/address data. |
| `employees` | Workforce profile and collector role. It may map to one login user; employee code and active user mapping are unique per business. |
| `assignments` | Effective-dated Customer-to-Collector assignment. A GiST exclusion constraint prevents overlapping active ranges for one customer. |

An Assignment is historical, not merely a mutable `collector_id` on Customer.
This enables accurate “who owned this customer on that date?” reporting.

### 5.3 Customers

| Table | Purpose and important rules |
|---|---|
| `customers` | Tenant-scoped customer identity, stable customer code, display name, lifecycle state, onboarding date, and searchable metadata. It contains no lending fields. |
| `customer_addresses` | Typed, effective customer addresses with at most one active primary address per customer. |
| `customer_contacts` | Phone, email, WhatsApp, or other contact values; at most one active primary contact of each type. |
| `customer_notes` | Attributed operational notes with visibility controls. |
| `customer_documents` | Metadata for encrypted object storage: object key, MIME type, size, SHA-256, document type, and expiry. Document bytes are not stored in PostgreSQL. |

Customer search uses normalized `search_name` and `search_phone`, backed by
trigram GIN indexes. Application writes must normalize these fields
deterministically. Exact code/phone searches should be attempted before fuzzy
name search.

### 5.4 Schedules and Collections

| Table | Canonical concept | Purpose and important rules |
|---|---|---|
| `collection_plans` | Payment Schedule | Defines cadence, expected amount, start/end dates, currency, and status. Weekly days use ISO values 1–7. |
| `collection_schedule` | Occurrence | One expected payment event generated from a plan. Amount received and state summarize linked active collections. Paid occurrences exactly equal expected amount; skipped/cancelled occurrences receive zero. |
| `collections` | Collection | Immutable receipt of money with customer, occurrence, collector, device, method, amount, collection timestamp, business date, and idempotency key. |
| `collection_adjustments` | Adjustment | Authorized additive correction to a collection. It preserves the original fact and requires reason and approver. |
| `payment_transactions` | Payment settlement | Optional provider/cash settlement record for a collection. Provider reference is tenant-unique where present. |
| `pending_collections` | Pending projection | Rebuildable one-row-per-unresolved-occurrence worklist. Remaining amount is constrained to expected minus received. |

`customer_payment_history` is a view, not another mutable table. It joins each
collection to its schedule and exposes the original amount, summed
adjustments, effective amount, and settlement information without duplicating
financial facts.

A missed payment is represented by an unresolved or explicitly skipped
Occurrence, not by a zero-value Collection. Partial payments are multiple
Collections or a Collection with a partial outcome; their sum updates the
Occurrence. The application must lock the occurrence row while applying a
receipt so concurrent payments cannot exceed the expected amount unless a
future, explicitly approved overpayment policy is introduced.

### 5.5 Expenses and Reports

| Table | Purpose and important rules |
|---|---|
| `expenses` | Tenant expense fact with branch/employee, business date, exact amount, approval state, receipt object metadata, and offline mutation ID. |
| `daily_reports` | Versioned aggregate snapshot per business/date/branch/employee/currency scope. |
| `monthly_reports` | Versioned aggregate snapshot per month and reporting scope. `report_month` must be the first day of the month. |
| `yearly_reports` | Versioned aggregate snapshot per year and reporting scope. |

Report tables are performance projections, not accounting ledgers. Each row
stores `generated_at`, `generation_version`, and `source_watermark`, allowing a
result to be reproduced and compared with later corrections. Regeneration uses
upsert by the unique report scope. Real-time detail always comes from
collections, adjustments, occurrences, and expenses.

### 5.6 System, Sync, and Audit

| Table | Purpose and important rules |
|---|---|
| `notifications` | User/employee-directed in-app or push message with send/read state and JSON payload. |
| `devices` | Hashed installation identity, platform/app metadata, push-token ciphertext, trust state, and last-seen time. |
| `sync_queue` | Durable server receipt and processing state for each client mutation. Unique device mutation IDs make retries safe. Payload and error details are JSON objects. |
| `sync_change_log` | Ordered tenant change feed. Its bigint sequence is the pull cursor and includes upsert/delete operation, entity ID, row version, and payload. |
| `sync_cursors` | Per-device last acknowledged sequence and last successful synchronization time. |
| `audit_logs` | Append-only security and business-action evidence with actor, entity, before/after JSON, result, source, request, and network context. |
| `app_settings` | Versioned JSON settings at global, business, or business-user scope. A unique expression index prevents duplicate effective keys. |

The server-side `sync_queue` is intentionally distinct from a mobile device's
local queue. It provides idempotency, processing evidence, retry state, and
conflict responses after requests reach the server.

## 6. Relationship and Integrity Rules

### Tenant isolation

Operational tables repeat `business_id` and reference parents through
`(business_id, id)`. This controlled repetition is an integrity boundary, not
business-data denormalization. It prevents a valid UUID from another tenant
being attached accidentally or maliciously.

Row-Level Security (RLS) is enabled and forced on tenant tables. Each request
transaction must execute:

```sql
SET LOCAL app.business_id = '<authenticated-business-uuid>';
```

The runtime role must not own tables and must not have `BYPASSRLS`. Migration,
system administration, global authentication, and cross-tenant worker
operations use separate, tightly controlled roles. A connection pool must
reset session state; `SET LOCAL` is preferred because it ends with the
transaction.

### Financial invariants

- Collection amount is positive.
- Received occurrence amount cannot exceed expected amount.
- A paid occurrence equals its expected amount.
- Partial means greater than zero and less than expected.
- Skipped or cancelled occurrences receive zero.
- Collection financial fields cannot be updated after insert; the reference
  trigger requires an Adjustment instead.
- Adjustment amount cannot be zero and must reference a Collection in the same
  business.
- Audit rows cannot be updated or deleted.
- Currency is explicit at each financial layer.

Projection writers must run in the same transaction as the source change, or
use a transactional outbox/change feed and be safely repeatable. A nightly
reconciliation job compares schedule totals, pending projections, and report
snapshots with source facts.

## 7. Offline Synchronization Design

### Push protocol

1. The client creates an entity UUID and `client_mutation_id`.
2. It writes locally first and appends a local queue item atomically.
3. The server inserts or finds `(business_id, device_id,
   client_mutation_id)` in `sync_queue`.
4. An already-applied mutation returns the stored result without performing a
   second financial write.
5. A new mutation validates tenant ownership, permission, referenced versions,
   and domain invariants in one database transaction.
6. The transaction writes source rows, audit evidence, and `sync_change_log`;
   the queue becomes `applied`, `conflict`, or retryable/dead-letter failure.

### Pull protocol

Clients request changes after their `sync_cursors.last_change_sequence`. The
server returns ordered `sync_change_log` rows and a high-water mark. The device
applies the batch in a local transaction, then acknowledges the sequence. A
delete operation carries a tombstone; the client must not resurrect it from an
older queued edit.

### Conflict policy

There is no universal last-write-wins policy.

| Data class | Resolution |
|---|---|
| Collection or expense creation | Idempotent create by client mutation ID; duplicate is replayed, not inserted. |
| Collection correction | Explicit Adjustment requiring authorization and reason. |
| Customer profile/settings | Optimistic concurrency using `row_version`; conflicting fields are returned for user or rule-based merge. |
| Assignment/schedule | Server validates effective ranges and schedule invariants; overlap is rejected. |
| Delete versus stale edit | Tombstone wins unless an authorized explicit restore operation is introduced. |

`sync_change_log` retention must exceed the supported offline window. A client
behind the retained sequence performs a full tenant resynchronization. Payloads
must exclude secrets, password/token hashes, and unnecessarily sensitive data.

## 8. Index Strategy

The reference DDL defines the initial indexes. The highest-value access paths
are:

- active unique business, branch, employee, and customer codes;
- exact and trigram customer search;
- daily worklist on business, branch, date, status, and customer;
- collector Assignment lookup by effective date;
- customer and collector collection histories ordered by business date/time;
- unique collection/expense mutation IDs;
- unique payment-provider references;
- pending worklist by collector/date/status;
- report scope/date indexes;
- device queue state and next-attempt time;
- tenant sync sequence;
- audit entity/time and actor/time;
- partial indexes excluding soft-deleted or completed rows.

Large append-oriented tables also receive BRIN indexes on time/date. BRIN is
small and useful for broad date scans; B-tree remains necessary for selective
tenant/customer/collector lookups.

Production query rules:

- use keyset pagination such as `(collected_at, id) < (:time, :id)`, not deep
  `OFFSET`;
- always lead operational predicates with `business_id`;
- select explicit columns rather than loading JSON/documents into list views;
- verify important queries with `EXPLAIN (ANALYZE, BUFFERS)` against
  production-scale synthetic data;
- remove unused indexes only after checking `pg_stat_user_indexes`, because
  each index increases offline-sync write cost.

Foreign-key source columns are indexed where they participate in deletes,
joins, or business access paths. New query patterns require evidence before
adding redundant indexes.

## 9. Reporting and Scale

The baseline design supports 100,000 customers and millions of collections on
a properly sized PostgreSQL instance. It begins with non-partitioned tables:
this preserves simple unique constraints, foreign keys, and query plans.

Before partitioning, use:

- connection pooling with PgBouncer in transaction mode;
- bounded API concurrency and short transactions;
- tuned autovacuum/analyze settings on `collections`, `sync_change_log`, and
  `audit_logs`;
- periodic `VACUUM (ANALYZE)` monitoring, not manual routine full vacuum;
- report snapshots for dashboards and broad historical totals;
- a read replica for heavy exports when replication lag is acceptable;
- object storage for documents and generated exports;
- archive policies for old sync payloads and audit partitions.

Consider monthly range partitioning of `collections`, `sync_change_log`, and
`audit_logs` only when measured table/index size, maintenance time, or query
latency justifies it. Tenant hash subpartitioning is not a default: 100,000
customers does not itself justify hundreds of partitions. A partitioning ADR
must specify global idempotency enforcement, partition pruning, foreign-key
behavior, retention, and operational tooling before migration.

Materialized views may be introduced for expensive analytical queries, but
their refresh watermark and staleness must be visible. Redis can cache
dashboards; it is never a financial source of truth.

## 10. Migration Strategy

### Initial build order

1. Extensions, schema, domains, and helper functions.
2. Users, permissions, roles, and businesses.
3. Role assignments, branches, employees, devices, and sessions.
4. Customers and customer child tables.
5. Plans, occurrences, assignments, collections, adjustments, and settlement.
6. Pending projection, expenses, reports, notifications, sync, audit, and
   settings.
7. Views, triggers, RLS policies, and privileges.
8. Seed immutable permission codes and approved global roles.

### Production changes

Use Alembic revisions with one coherent change per revision. Every revision has
a tested upgrade path; downgrade is supplied only when it cannot destroy
committed business facts. Data-destructive rollback is replaced by a forward
repair migration and restore runbook.

Apply expand-migrate-contract:

1. add nullable columns or new tables;
2. deploy code able to read old and new representations;
3. backfill in small, resumable, tenant-bounded batches;
4. validate counts, checksums, and invariants;
5. add constraints with `NOT VALID`, then `VALIDATE CONSTRAINT`;
6. build large indexes with `CREATE INDEX CONCURRENTLY` outside a migration
   transaction;
7. switch reads, observe, and only later remove old structures.

Never combine a long table rewrite with an application deploy. Set
`lock_timeout` and `statement_timeout`, inspect blockers, rehearse against a
production-size clone, and record migration start/end, row counts, and
validation results. Migrations run under a privileged migration role; the API
role receives only the minimum CRUD/sequence/function privileges afterward.

## 11. Security and Privacy

- Password and refresh-token values are one-way hashed; push tokens are
  encrypted before persistence.
- Customer document and expense receipt bytes live in private encrypted object
  storage. PostgreSQL stores opaque keys, type, size, and SHA-256 only.
- Database storage, WAL, snapshots, backups, and replicas are encrypted.
- TLS is required for every database connection.
- Logs and sync payloads avoid passwords, bearer tokens, government-document
  values, and unnecessary contact details.
- PII access and export are audited.
- Tenant RLS is defense in depth; service authorization and composite tenant
  foreign keys remain mandatory.
- Database credentials are separated for migration, application, worker,
  reporting, and break-glass administration.

Retention periods for financial, tax, identity, and audit data depend on
jurisdiction and contract. Legal approval is required before hard-coded
retention or erasure schedules are shipped.

## 12. Backup and Recovery Strategy

Recommended production objectives, subject to commercial approval:

- **RPO:** 5 minutes or better using continuous WAL archiving.
- **RTO:** 60 minutes for the primary regional service.
- daily automated snapshots plus continuous point-in-time recovery;
- at least one encrypted cross-account or cross-region backup copy;
- object lock/immutability on backup storage;
- retention tiers such as 35 daily, 12 monthly, and 7 annual recovery points,
  adjusted to legal obligations;
- independent versioning and backup of customer-document object storage;
- backup of migration history, database roles/grants, extensions, and
  configuration—not secrets in source control.

A backup is not accepted until restoration is tested. Run monthly automated
restore-and-integrity checks and a quarterly disaster-recovery exercise.
Validation includes row counts, foreign-key checks, latest collection totals,
report reconciliation, tenant isolation tests, and document-object sampling.
Record achieved recovery time and recovery point.

Redis is disposable cache/coordination infrastructure. Its loss may invalidate
sessions or delay work, but must never lose a committed Collection. Rebuild
projections from PostgreSQL after recovery.

## 13. Validation and Database Test Plan

Before implementation approval, execute the reference design on a clean
PostgreSQL 16+ instance and test:

- clean upgrade and schema recreation from Alembic;
- UUID, amount, status, date, and uniqueness constraints;
- every same-tenant and attempted cross-tenant foreign key;
- RLS for two businesses through pooled connections;
- token rotation/reuse and append-only audit behavior;
- duplicate offline mutation replay;
- simultaneous partial collections against one occurrence;
- adjustment rather than financial-row rewrite;
- Assignment overlap rejection;
- soft-delete propagation through the change feed;
- report totals and pending projection reconciliation;
- customer search, daily collector worklist, history, audit, and sync plans at
  100,000-customer/multi-million-collection scale;
- backup restore and application smoke tests.

Database constraint failures must map to stable service error codes; raw
constraint names or SQL details must not be exposed to clients.

## 14. Required Architecture Decisions

Implementation is gated on accepted ADRs for:

1. UUIDv7 generation and monotonicity across Flutter and Python.
2. Shared-schema multi-tenancy, RLS roles, and connection-pool hygiene.
3. Offline change-feed retention, tombstone duration, and full-resync protocol.
4. Conflict resolution for each mutable aggregate.
5. Immutable Collections and the Adjustment authorization workflow.
6. Report snapshot refresh and financial reconciliation.
7. Partitioning trigger thresholds—not partitioning itself on day one.
8. Backup RPO/RTO, retention, and regional recovery topology.

Core entities—Customer, Collection, Assignment, Collector, Payment Schedule,
Occurrence, Adjustment, and Audit Log—require architecture and product approval
before their meaning or relationships change. AI coding assistants must not
rename them, bypass tenant isolation or offline rules, add a second data
architecture, alter financial history in place, or change schema contracts
without the corresponding migration and ADR.

## 15. Deliberate Trade-offs

- Repeating `business_id` costs a small amount of storage but makes tenant
  boundaries enforceable at the database layer.
- Snapshot report tables duplicate derived totals but keep dashboards fast and
  reproducible; source facts remain normalized.
- A mutable occurrence summary speeds field worklists, while immutable
  Collection and Adjustment facts preserve trust. Reconciliation detects drift.
- JSONB is limited to flexible payloads, settings, and audit context. Core
  searchable business fields remain typed and constrained.
- Soft deletion increases storage and query discipline, but is required for
  offline tombstones and historical evidence.
- Starting without partitions keeps integrity and operations simple. The schema
  adds selective B-tree and BRIN indexes and leaves partitioning to measured
  scale evidence.
