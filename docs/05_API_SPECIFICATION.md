# Vasool OS API Specification

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Design ready for architecture review |
| Last updated | 2026-07-24 |
| Owner | Vasool OS Engineering |
| API family | `/api/v1` |
| Machine-readable contract | `docs/openapi/vasool-os-v1.yaml` |
| Database contract | `docs/04_DATABASE_DESIGN.md` |
| Next review | Before implementing the first business endpoint |

This document defines the public mobile/backend contract. The OpenAPI 3.1 file
is authoritative for paths, parameters, JSON Schema validation, response
models, examples, error responses, permissions, and operation identifiers.
This guide defines the rules that apply across those operations.

Vasool OS is recurring collection-management software. It is not lending
software. API names and payloads must not introduce interest, underwriting,
credit scoring, collateral, lending penalties, or loan-origination concepts.

## 1. Contract Goals

The API is designed to be:

- deterministic enough for generated Dart and Python models;
- safe under mobile retries and intermittent connectivity;
- tenant isolated at every authorization and persistence boundary;
- fast for daily field workflows;
- explicit about concurrency and financial-history corrections;
- versioned without silently changing existing client behavior;
- explainable through stable errors, audit context, and source watermarks.

No implementation code is prescribed here. FastAPI and Flutter must conform to
this contract rather than independently interpreting it.

## 2. Protocol and Representation

- HTTPS is mandatory. Plain HTTP is allowed only on an isolated developer
  loopback interface.
- The base path is `/api/v1`.
- Request and response media type is `application/json; charset=utf-8`.
- JSON member names use `snake_case`.
- Unknown request members are rejected unless the relevant schema explicitly
  permits extension data.
- UUIDs are canonical lower-case strings. Clients may generate UUIDv7 values
  offline.
- Timestamps are RFC 3339 UTC values such as `2026-07-24T05:00:00Z`.
- Business dates use ISO `YYYY-MM-DD` and the business time zone.
- Monetary values are strings with exactly two decimal places. JSON numbers
  must not carry financial amounts.
- Currency is an uppercase ISO 4217 code, initially `INR`.
- Empty optional values are JSON `null`; omitted values mean “not supplied.”
- Collections returned from list endpoints are always arrays, including when
  empty.

Clients send `Accept: application/json`. The server returns
`Content-Type: application/json` and may apply gzip or Brotli transport
compression when supported.

## 3. Authentication and Tenant Context

Access tokens are signed JWTs with a default 15-minute lifetime. Refresh tokens
are opaque, rotating, single-use credentials with a default 30-day absolute
lifetime. The server stores only refresh-token hashes.

The access token contains, at minimum:

| Claim | Meaning |
|---|---|
| `iss` | Approved Vasool OS issuer |
| `aud` | `vasool-os-mobile` |
| `sub` | User UUID |
| `sid` | Session UUID |
| `jti` | Unique access-token UUID |
| `iat`, `nbf`, `exp` | Standard numeric timestamps |
| `device_id` | Bound device UUID |
| `memberships_version` | Authorization-cache invalidation version |

Tenant roles and permissions are resolved server-side. They are not trusted
solely because a stale JWT contains them.

Except for login, refresh, and forgot-password, clients send:

```http
Authorization: Bearer <access-token>
```

Tenant operations also require:

```http
X-Business-ID: 019c79f8-9c57-769a-b9e6-f52eb51322c1
```

The business must be an active membership of the authenticated user. A missing
or unauthorized tenant returns `403`; the server never falls back to a default
business for a write.

## 4. Standard Headers

| Header | Direction | Required | Rule |
|---|---|---:|---|
| `Authorization` | Request | Authenticated operations | Bearer access token. |
| `X-Business-ID` | Request | Tenant operations | Active Business UUID. |
| `X-Request-ID` | Both | Optional request; always response | UUID correlation ID. Invalid client values are replaced and reported as a warning. |
| `X-Device-ID` | Request | Sync and collection writes | Registered device UUID bound to user/session. |
| `Idempotency-Key` | Request | Retriable mutations | UUID retained with request hash and result for at least 30 days. |
| `If-Match` | Request | Updates and deletes | Strong ETag such as `"7"`. |
| `ETag` | Response | Versioned single resources | Strong ETag derived from `row_version`. |
| `Location` | Response | Created resources/jobs | Relative canonical resource URI. |
| `Retry-After` | Response | `423`, `429`, selected `503` | Integer seconds. |
| `WWW-Authenticate` | Response | `401` | Bearer failure metadata without secrets. |

Header values and tokens must never be written to application logs.

## 5. Response Envelopes

### Success

```json
{
  "data": {
    "id": "019c7a50-39f9-7d56-b658-47cfd32ef136",
    "version": 7
  },
  "meta": {
    "request_id": "019c7a52-14b7-7100-a13f-8e15a7866bf8",
    "timestamp": "2026-07-24T04:35:00Z",
    "api_version": "v1"
  }
}
```

### Error

```json
{
  "error": {
    "code": "concurrency.conflict",
    "message": "The resource changed since it was read.",
    "details": [
      {
        "field": "version",
        "reason": "stale",
        "current_version": 8
      }
    ],
    "retryable": false
  },
  "meta": {
    "request_id": "019c7af4-f236-7d84-a513-8963283deae9",
    "timestamp": "2026-07-24T05:37:00Z",
    "api_version": "v1"
  }
}
```

`message` is safe for display but is not a stable machine contract. Flutter
switches only on `error.code`. Field errors use JSON member paths such as
`contacts[0].value`. Database exception details and constraint names are never
returned.

## 6. HTTP Status Contract

| Status | Meaning |
|---:|---|
| `200` | Read/update succeeded or an idempotent mutation result was replayed. |
| `201` | Resource created. |
| `202` | Asynchronous work accepted. |
| `400` | Malformed JSON, parameter, header, cursor, or date range. |
| `401` | Access/refresh credential is missing, invalid, expired, or revoked. |
| `403` | Tenant membership or permission denied. |
| `404` | Resource is absent, soft-deleted, or intentionally hidden. |
| `409` | State, uniqueness, idempotency-hash, or sync conflict. |
| `410` | Sync cursor is outside the retained change window. |
| `412` | `If-Match` does not match current version. |
| `413` | Body or sync batch exceeds its limit. |
| `422` | Valid request violates a business invariant. |
| `423` | Account is temporarily locked. |
| `429` | Rate limit exceeded. |
| `500` | Unexpected server failure with an opaque request ID. |
| `503` | Dependency unavailable; mutation outcome is explicitly known or idempotently recoverable. |

Validation failures use `400` rather than FastAPI's default `422`. `422` is
reserved for domain rules.

## 7. Error Code Namespaces

Stable codes use `<domain>.<condition>`:

- `auth.invalid_credentials`, `auth.access_token_expired`,
  `auth.refresh_token_invalid`, `auth.token_reuse_detected`;
- `authorization.forbidden`, `tenant.not_available`;
- `request.invalid_json`, `request.invalid_parameter`,
  `request.validation_failed`, `request.payload_too_large`;
- `resource.not_found`, `resource.already_deleted`;
- `concurrency.precondition_required`, `concurrency.conflict`;
- `idempotency.key_reused_with_different_request`;
- `customer.code_conflict`, `customer.active_schedule_exists`;
- `collection.amount_exceeds_remaining`,
  `collection.currency_mismatch`, `collection.financial_fields_immutable`;
- `sync.conflict`, `sync.full_resync_required`,
  `sync.batch_too_large`;
- `rate_limit.exceeded`, `dependency.unavailable`,
  `internal.unexpected`.

New error codes may be added within v1. Existing codes cannot change meaning.

## 8. Pagination, Filtering, Sorting, and Search

Lists use opaque keyset cursors:

```json
{
  "data": {
    "items": [],
    "page": {
      "limit": 50,
      "next_cursor": null,
      "has_more": false
    }
  },
  "meta": {
    "request_id": "019c7b00-7b3f-7e8e-9c4a-46e16274263e",
    "timestamp": "2026-07-24T05:45:00Z",
    "api_version": "v1"
  }
}
```

- Default limit is 50; ordinary maximum is 100.
- Cursors bind to tenant, caller visibility, filters, and sorting. Changing any
  of those starts a new pagination sequence.
- Invalid, altered, or expired cursors return `400 request.invalid_parameter`.
- Deep numeric offsets are unsupported.
- Sort fields are explicit allowlists. Prefix `-` means descending.
- Date ranges are inclusive business dates.
- `q` performs normalized code/phone/name search. Exact code and phone matches
  rank before fuzzy name matches.
- Soft-deleted records are excluded. There is no public `include_deleted`
  switch.

## 9. Optimistic Concurrency

Single-resource responses include `ETag: "<row_version>"` and a JSON `version`.
PUT/DELETE operations require the latest ETag in `If-Match`.

If no precondition is sent, the server returns:

```http
428 Precondition Required
```

If it is stale, the server returns `412` and the current version in error
details. Offline batch updates provide `base_version`; their conflicts are
returned per mutation instead of aborting the entire batch.

There is no universal last-write-wins rule. Collections are financial facts:
their amount, customer, occurrence, currency, method, collector, and collected
time are immutable. Corrections use the Adjustment workflow, while the required
`PUT /collections/{id}` endpoint is limited to non-financial metadata and
authorized voiding.

## 10. Idempotency

All retriable mutations identify the operation twice:

- `Idempotency-Key` identifies the HTTP request; and
- `client_mutation_id` or `mutation_id` identifies the offline domain command.

The server stores the key, tenant, user, normalized request hash, status, and
response. A retry with the same content replays the original status/body. The
same key with different content returns
`409 idempotency.key_reused_with_different_request`.

Clients must retain mutation IDs until the server acknowledges an applied or
terminal rejected result.

## 11. Endpoint Header Profiles

Endpoint tables below use these profiles:

| Profile | Headers |
|---|---|
| `PUBLIC` | `Content-Type`, optional `X-Request-ID` |
| `AUTH` | `Authorization`, optional `X-Request-ID` |
| `TENANT-READ` | `Authorization`, `X-Business-ID`, optional `X-Request-ID` |
| `TENANT-WRITE` | `TENANT-READ` + `Idempotency-Key`; `X-Device-ID` where stated |
| `VERSIONED-WRITE` | `TENANT-WRITE` + `If-Match` |
| `SYNC` | `Authorization`, `X-Business-ID`, `X-Device-ID`, `X-Request-ID`; upload/resolution also require `Idempotency-Key` |

The OpenAPI operation is authoritative for the exact header list.

## 12. Authentication Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `POST /auth/login` | Create session. `PUBLIC`; no permission. | `LoginRequest`; identifier 3–254 chars, password 8–1024, device UUID/platform/version. | `200 AuthEnvelope`; `400`, `401`, `423`, `429`. | `{"identifier":"collector@example.com","password":"…","device":{…}}` → tokens, profile, memberships. Never reveal account existence; access token defaults to 15 minutes. |
| `POST /auth/logout` | Revoke session. `AUTH`; `auth.logout`. | Optional `LogoutRequest.all_sessions`. | `200 MutationEnvelope`; `401`. | `{"all_sessions":false}` → `{"status":"accepted",…}`. Idempotent; revokes current token family. |
| `POST /auth/refresh` | Rotate token. `PUBLIC` + device header; no permission. | `RefreshRequest.refresh_token`, 32–4096 chars. | `200 TokenEnvelope`; `400`, `401`, `409`, `429`. | `{"refresh_token":"rt_…"}` → new access/refresh pair. Reuse revokes family. |
| `GET /auth/profile` | Read identity/memberships. `AUTH`; `profile.read`. | No query/body. | `200 ProfileEnvelope` + ETag; `401`. | `GET` → user and active business memberships. |
| `PUT /auth/profile` | Update display name/locale. `AUTH` + idempotency + If-Match; `profile.update`. | `ProfileUpdateRequest`; at least one approved field. | `200 ProfileEnvelope`; `400`, `401`, `409`, `412`. | `{"display_name":"Arul Kumar","locale":"ta-IN"}` → updated profile/version. Verification fields use separate flows. |
| `POST /auth/change-password` | Replace password. `AUTH` + idempotency; `profile.change_password`. | Current/new password; new minimum 12 chars; optional session revocation. | `200 MutationEnvelope`; `400`, `401`, `429`. | `{"current_password":"…","new_password":"…","revoke_other_sessions":true}` → accepted. New value cannot equal current. |
| `POST /auth/forgot-password` | Start recovery. `PUBLIC` + idempotency; no permission. | Identifier 3–254 chars. | Always `202 MutationEnvelope` for accepted shape; `400`, `429`. | `{"identifier":"collector@example.com"}` → accepted. Known and unknown accounts receive identical response/timing envelope. |

## 13. Customer Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `GET /customers` | List visible customers. `TENANT-READ`; `customers.read`. | Cursor/limit; status, branch, collector, q, updated-after; allowlisted sort. | `200 CustomerListEnvelope`; `400`, `401`, `403`. | `GET /customers?status=active&limit=50&sort=display_name` → items/page. Collectors see assigned customers; deleted rows excluded. |
| `POST /customers` | Create customer. `TENANT-WRITE` + optional device; `customers.create`. | `CustomerCreateRequest`; client UUID, code, name, onboarding date; bounded contacts/addresses. | `201 CustomerEnvelope` + Location/ETag; `400`, `401`, `403`, `409`. | `{"id":"…","customer_code":"C-1042","display_name":"Meena Stores",…}` → customer/version. Tenant code/contact uniqueness applies. |
| `GET /customers/{id}` | Read customer detail. `TENANT-READ`; `customers.read`. | UUID path; optional include list. | `200 CustomerEnvelope` + ETag; `401`, `403`, `404`. | `GET /customers/{id}?include=contacts,active_plan` → profile. Soft-deleted/invisible rows return 404. |
| `PUT /customers/{id}` | Replace mutable profile fields. `VERSIONED-WRITE`; `customers.update`. | UUID path; `CustomerUpdateRequest`; latest ETag. | `200 CustomerEnvelope`; `400`, `401`, `403`, `404`, `409`, `412`. | `{"customer_code":"C-1042","display_name":"Meena Super Stores","status":"active"}` → updated customer. Cannot change collection history or plans. |
| `DELETE /customers/{id}` | Soft-delete customer. `VERSIONED-WRITE`; `customers.delete`. | UUID path; required 3–240 char reason query. | `200 MutationEnvelope`; `401`, `403`, `404`, `409`, `412`. | `DELETE /customers/{id}?reason=Duplicate` → accepted. History remains; active schedules must be closed/transferred. |
| `GET /customers/search` | Fast ranked lookup. `TENANT-READ`; `customers.read`. | Required q 2–100; optional branch/collector; limit 1–25. | `200 CustomerSearchEnvelope`; `400`, `401`, `403`. | `GET /customers/search?q=9876543211&limit=10` → ranked matches. p95 target below 150 ms. |
| `GET /customers/history` | Read customer timeline. `TENANT-READ`; `customers.history.read`. | Required customer UUID; event types/date range/cursor/limit. | `200 HistoryEnvelope`; `400`, `401`, `403`, `404`. | `GET /customers/history?customer_id={id}&event_type=collection,adjustment` → timeline. Adjustments remain distinct. |

## 14. Collection Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `GET /collections/today` | Daily occurrence worklist. `TENANT-READ`; `collections.worklist.read`. | Business date, status, branch, collector, cursor/limit/sort. | `200 TodayCollectionsEnvelope`; `400`, `401`, `403`. | `GET /collections/today?status=pending,partial` → expected/received/remaining rows. Business-time-zone date; assignment visibility enforced. |
| `POST /collections` | Record receipt. `TENANT-WRITE` + required device; `collections.create`. | `CollectionCreateRequest`; UUIDs, positive money, currency, method, UTC time, outcome. | `201 CollectionEnvelope`; `400`, `401`, `403`, `404`, `409`, `422`. | Full cash example is embedded in OpenAPI. Server locks occurrence and atomically updates totals/projections/audit/change feed. |
| `PUT /collections/{id}` | Update metadata or void. `VERSIONED-WRITE`; `collections.update_metadata`, plus `collections.void` when voiding. | Note/receipt or `status=voided` with reason. | `200 CollectionEnvelope`; `400`, `401`, `403`, `404`, `409`, `412`, `422`. | `{"status":"voided","void_reason":"Duplicate entry confirmed"}` → recalculated version. Financial fields are immutable. |
| `GET /collections/history` | Filtered financial history. `TENANT-READ`; `collections.history.read`. | Customer/collector/branch/date/method/status, cursor/limit/sort. | `200 CollectionListEnvelope`; `400`, `401`, `403`. | `GET /collections/history?customer_id={id}&from=2026-07-01&to=2026-07-31` → original/effective amounts. Large ranges require an entity filter. |
| `POST /collections/partial-payment` | Record below remaining amount. `TENANT-WRITE` + device; `collections.create`. | `PartialPaymentRequest`; amount must be positive and below locked remaining amount. | `201 CollectionWithOccurrenceEnvelope`; `400`, `401`, `403`, `404`, `409`, `422`. | `{"occurrence_id":"…","amount_received":"200.00",…}` → collection + partial occurrence. Remains pending. |
| `POST /collections/missed-payment` | Defer or skip occurrence. `VERSIONED-WRITE` + device; `collections.mark_missed`. | Mutation/occurrence UUID, reason, resolution, timestamp; defer requires next date. | `200 OccurrenceEnvelope`; `400`, `401`, `403`, `404`, `409`, `412`. | `{"resolution":"defer","next_attempt_on":"2026-07-25",…}` → occurrence. No zero-value Collection. |
| `GET /collections/pending` | Read pending projection. `TENANT-READ`; `collections.pending.read`. | Status, due-before, branch, collector, cursor/limit/sort. | `200 PendingListEnvelope`; `400`, `401`, `403`. | `GET /collections/pending?status=overdue,partial` → pending rows. Projection is rebuildable; collection facts are authoritative. |

## 15. Dashboard Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `GET /dashboard/summary` | KPI totals. `TENANT-READ`; `dashboard.read`. | Optional branch/collector/from/to; default current business date. | `200 DashboardSummaryEnvelope`; `400`, `401`, `403`. | `GET /dashboard/summary` → counts, amounts, watermark, finality. |
| `GET /dashboard/charts` | Bounded series. `TENANT-READ`; `dashboard.read`. | 1–5 metrics, interval, required range, optional scope. | `200 ChartEnvelope`; `400`, `401`, `403`. | `GET /dashboard/charts?metric=collected,pending&interval=day&from=…&to=…` → series. Day range max 366. |
| `GET /dashboard/recent` | Recent authorized activity. `TENANT-READ`; `dashboard.read`. | Types, branch, collector; limit 1–50. | `200 RecentActivityEnvelope`; `401`, `403`. | `GET /dashboard/recent?types=collection,customer&limit=10` → activity. Fields are permission filtered. |

## 16. Report Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `GET /reports/daily` | Daily totals/rows. `TENANT-READ`; `reports.daily.read`. | Required from/to; scope, group-by, cursor/limit; max 93 days. | `200 ReportEnvelope`; `400`, `401`, `403`. | `GET /reports/daily?from=2026-07-24&to=2026-07-24` → rows/totals/watermark. |
| `GET /reports/weekly` | ISO-week totals. `TENANT-READ`; `reports.weekly.read`. | Required range; scope/group-by/cursor/limit; max two years. | `200 ReportEnvelope`; `400`, `401`, `403`. | `GET /reports/weekly?from=2026-01-01&to=2026-06-30` → ISO Monday–Sunday rows. |
| `GET /reports/monthly` | Calendar-month totals. `TENANT-READ`; `reports.monthly.read`. | First-day from/to months; scope/group-by/cursor/limit; max five years. | `200 ReportEnvelope`; `400`, `401`, `403`. | `GET /reports/monthly?from_month=2026-01-01&to_month=2026-07-01` → month rows. |
| `GET /reports/customer` | Customer statement. `TENANT-READ`; `reports.customer.read`. | Required customer/range; include list/cursor/limit. | `200 CustomerReportEnvelope`; `400`, `401`, `403`, `404`. | `GET /reports/customer?customer_id={id}&from=…&to=…` → totals/timeline. Notes need extra permission. |
| `GET /reports/export` | Queue export. `TENANT-READ` + idempotency; `reports.export`. | Type, format, range; optional branch/collector/customer. | `202 ExportJobEnvelope` + Location; `400`, `401`, `403`, `409`. | `GET /reports/export?report_type=daily&format=xlsx&from=…&to=…` → queued job. Signed download is notified asynchronously. |

`GET /reports/export` is retained because it is a required contract. It creates
an asynchronous job, so v2 should replace it with `POST /report-exports`.

## 17. Settings and Notification Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `GET /settings` | Read effective or scoped settings. `TENANT-READ`; `settings.read`. | Scope `effective`, `business`, or `user`. | `200 SettingsEnvelope` + ETag; `401`, `403`. | `GET /settings?scope=effective` → typed approved key/value map. Secrets never returned. |
| `PUT /settings` | Atomic scoped update. `VERSIONED-WRITE`; `settings.update`; business scope also needs `settings.business.update`. | Scope + 1–50 approved values. | `200 SettingsEnvelope`; `400`, `401`, `403`, `409`, `412`. | `{"scope":"user","values":{"appearance.theme":"dark"}}` → effective version. Unknown/read-only keys reject the entire request. |
| `GET /notifications` | User inbox. `TENANT-READ`; `notifications.read`. | Unread/type/cursor/limit. | `200 NotificationListEnvelope`; `401`, `403`. | `GET /notifications?unread_only=true` → notifications/unread count/page. Own notifications only. |
| `PUT /notifications/read` | Mark selected/all read. `TENANT-WRITE`; `notifications.update`. | Either 1–100 IDs or `all=true` with before; read timestamp. | `200 MutationEnvelope`; `400`, `401`, `403`. | `{"notification_ids":["…"],"read_at":"2026-07-24T05:20:00Z"}` → accepted. Idempotent. |

## 18. Offline Sync Endpoints

| Operation | Purpose, auth, permission | Inputs and validation | Success and errors | Example exchange and business rules |
|---|---|---|---|---|
| `POST /sync/upload` | Push offline mutations. `SYNC` + idempotency; `sync.upload`. | Batch UUID/client time; 1–100 ordered mutations; max 1 MiB uncompressed. | `200 SyncUploadEnvelope`; `400`, `401`, `403`, `413`, `429`. | OpenAPI includes a collection mutation and per-item result. Items can be applied/replayed/conflict/rejected/retry without losing other outcomes. |
| `GET /sync/download` | Pull ordered changes. `SYNC`; `sync.download`. | Required numeric `after`; limit 1–1000; optional entity types. | `200 SyncDownloadEnvelope`; `400`, `401`, `403`, `410`, `429`. | `GET /sync/download?after=98410&limit=500` → changes, next cursor, high watermark. Strict sequence; tombstones included. |
| `POST /sync/conflicts` | Resolve eligible conflicts. `SYNC` + idempotency; `sync.conflicts.resolve`. | 1–50 conflict resolutions with latest server version. | `200 ConflictResolutionEnvelope`; `400`, `401`, `403`, `409`, `422`. | `{"resolutions":[{"conflict_id":"…","strategy":"merge","server_version":9,…}]}` → per-item results. Financial conflicts cannot use arbitrary merge/client-wins. |

### Sync Processing Rules

1. Mobile commits the local entity and queue entry atomically.
2. Upload order is preserved; each mutation has its own terminal or retryable
   outcome.
3. The server deduplicates `(business_id, device_id, mutation_id)`.
4. Domain write, audit record, change-feed entry, and mutation result commit in
   one database transaction.
5. Mobile applies a download page in one local transaction and advances its
   cursor only after success.
6. A delete change is a tombstone. It wins over an older queued edit.
7. `410 sync.full_resync_required` includes the minimum available sequence and
   starts a controlled full resynchronization.
8. Secrets, password/token hashes, and unnecessary PII never enter sync
   payloads.

## 19. Permission Catalog

Permissions are additive, tenant scoped, and checked on every operation:

```text
auth.logout
profile.read
profile.update
profile.change_password
customers.read
customers.create
customers.update
customers.delete
customers.history.read
collections.worklist.read
collections.create
collections.update_metadata
collections.void
collections.mark_missed
collections.history.read
collections.pending.read
dashboard.read
reports.daily.read
reports.weekly.read
reports.monthly.read
reports.customer.read
reports.export
settings.read
settings.update
settings.business.update
notifications.read
notifications.update
sync.upload
sync.download
sync.conflicts.resolve
```

An authenticated user with a permission can still be denied by branch,
Assignment, employee-status, device-trust, session, or entity ownership rules.

## 20. Rate Limits and Payload Limits

Initial limits are policy defaults and may become stricter by environment:

| Surface | Limit |
|---|---|
| Login | 5 attempts/minute per identifier and 20/minute per IP |
| Forgot password | 3/hour per identifier and 20/hour per IP |
| Refresh | 30/minute per session |
| Standard reads | 120/minute per user/business |
| Standard writes | 60/minute per user/business |
| Sync upload | 20/minute per device, 100 mutations, 1 MiB body |
| Sync download | 60/minute per device, 1000 changes/page |
| Report exports | 10/hour per user/business |
| Ordinary JSON body | 256 KiB |

Rate responses contain `Retry-After`. Financial requests already accepted by
the server must be replayable through idempotency even when a later retry is
rate limited.

## 21. Performance Budgets

Measured at server p95 under the target production load, excluding client
network transit:

| Operation | Budget |
|---|---:|
| Customer search | 150 ms |
| Open customer | 300 ms |
| Record collection | 500 ms |
| Today's worklist | 500 ms |
| Dashboard summary | 1 second |
| Sync upload, 100 simple mutations | 2 seconds |
| Sync download, 500 changes | 1 second |
| Synchronous report | 2 seconds |

Long exports are asynchronous. Background work never blocks field-collection
responses.

## 22. Security Requirements

- TLS 1.2+ is mandatory; TLS 1.3 is preferred.
- JWT algorithm and key identifiers are allowlisted; algorithm values from
  untrusted tokens never select verification behavior.
- Refresh rotation, password changes, role changes, voids, sync resolutions,
  exports, and tenant denials create audit evidence.
- CORS uses an explicit origin allowlist; mobile apps do not depend on CORS.
- Sensitive responses use `Cache-Control: no-store`.
- Search and not-found behavior must not disclose data across businesses.
- Request logging redacts authorization, refresh credentials, passwords,
  contact details, document keys, and sync payload values.
- Generated export URLs are short lived, tenant bound, and non-guessable.
- The backend sets the PostgreSQL RLS tenant context inside each transaction.

## 23. Versioning and Compatibility

- Breaking changes require `/api/v2`.
- Additive optional response fields are allowed in v1; Flutter must ignore
  unknown response members.
- Request schemas remain closed. New request fields are added as optional
  members through a reviewed contract revision.
- Fields are deprecated in OpenAPI before removal and remain supported for at
  least two stable mobile release cycles.
- Error codes and enum values are compatibility-sensitive. Adding an enum value
  requires mobile fallback behavior first.
- The server may reject unsupported app versions with a stable upgrade-required
  error and store-link metadata; this policy requires a separate ADR.

## 24. Implementation Acceptance Criteria

Before an endpoint is considered complete:

1. FastAPI's generated OpenAPI is diffed against
   `docs/openapi/vasool-os-v1.yaml`.
2. Flutter models and API clients compile from, or are contract-tested against,
   the same schemas.
3. Every declared status and stable error code has a test.
4. Tenant-crossing tests cover path, query, body, and referenced entity UUIDs.
5. Idempotency is tested under duplicate and concurrent requests.
6. ETag success, missing precondition, and stale precondition are tested.
7. Collection and sync concurrency tests prove no duplicate or disappearing
   committed transaction.
8. List ordering is deterministic and cursor pagination has no duplicates or
   omissions under concurrent inserts.
9. Logs contain request IDs but no secrets or prohibited PII.
10. Performance budgets are tested with production-scale synthetic data.

Major changes to authentication, tenant context, collection immutability,
conflict resolution, UUID generation, or versioning require an ADR before the
contract changes.
