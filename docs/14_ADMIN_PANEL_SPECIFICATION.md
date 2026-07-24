# Vasool OS Admin Panel Specification

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Approved functional specification |
| Owner | Vasool OS Product & Architecture |
| Last updated | 2026-07-24 |
| Next review | 2026-10-24 |
| Applies to | Responsive web administration experience |
| Canonical dependencies | Product Vision, API Specification, OpenAPI, Security Architecture, Database Design, Design System |

This document defines product behavior, information architecture, authorization,
states, data requirements, and acceptance criteria. It does not select a final
web framework or authorize uncontracted backend behavior.

## 1. Purpose and Outcomes

The Admin Panel gives authorized business and platform operators complete,
explainable visibility into collection operations without weakening tenant
isolation, financial history, or separation of duties.

It must enable an authorized operator to:

- understand today’s operational position within 10 seconds;
- find a customer, collection, employee, or exception quickly;
- configure branches, workforce, collection policy, and permitted payment
  methods;
- review and correct operational exceptions through auditable workflows;
- generate reproducible reports and controlled exports;
- review sessions, security events, record changes, and bulk-data activity;
- operate effectively on desktop, laptop, and tablet;
- distinguish fresh, stale, partial, and still-processing data;
- complete routine work without needing database or engineering access.

The panel is not a lending, underwriting, debt-recovery, payment-processing, or
accounting-general-ledger product. It records recurring payment expectations
and received collections. It must not introduce interest, principal, EMI,
credit scoring, disbursement, or coercive recovery concepts.

## 2. Scope and Release Boundaries

### 2.1 In scope

- authenticated responsive web shell;
- tenant and branch context;
- configurable operational dashboard;
- users, roles, permissions, sessions, and login history;
- business profile, branches, office hours, collection rules, and payment
  methods;
- customers, contacts, addresses, documents, notes, plans, history, and
  controlled import/export;
- collection worklists, history, exceptions, assignment, approvals, and
  calendar;
- reports and asynchronous exports;
- notification inbox, campaigns, and managed templates;
- business and personal settings;
- audit, security, export, and system-event views;
- Super Admin platform control plane separated from tenant administration.

### 2.2 Explicitly out of scope

- direct database mutation;
- editing or deleting immutable financial facts;
- arbitrary cross-tenant browsing by Super Admin;
- credit, lending, interest, collections-agency, or underwriting workflows;
- payment gateway settlement or custody until separately approved;
- tax filing or statutory accounting advice;
- background mass messaging without consent, policy, and provider controls;
- designing backend contracts inside frontend code;
- exposing API secrets, token values, password hashes, or encryption keys.

### 2.3 Technology target

The implementation may use React or Next.js with TypeScript. Material UI or
Tailwind CSS may provide primitives, but the Vasool OS Design System remains the
visual and behavioral source of truth. The application consumes versioned REST
APIs over HTTPS and uses access/refresh-token session architecture.

Framework selection requires an ADR covering routing, rendering strategy,
authorization boundaries, localization, accessibility, testing, telemetry,
deployment, and upgrade ownership. Server rendering must never cache
tenant-specific authenticated data across users.

## 3. Product Principles

1. **Explain the number.** Every total identifies scope, period, currency,
   finality, filters, and freshness.
2. **Safe before convenient.** Destructive, privileged, export, security, and
   financial-correction actions require proportional confirmation and audit.
3. **One canonical fact.** Summaries link to the filtered records that produced
   them.
4. **Role-shaped, not role-hidden only.** The server enforces permission and
   scope; the UI also avoids offering actions the user cannot perform.
5. **Fast operational paths.** Search, filtering, assignment, and exception
   review are optimized for repeated daily use.
6. **Preserve history.** Corrections are Adjustment/void workflows, never silent
   overwrites.
7. **Tenant and branch context are visible.** Users should never wonder which
   business or branch they are changing.
8. **Accessible at every density.** Tables, charts, dialogs, and bulk actions
   remain keyboard and screen-reader operable.
9. **Honest freshness.** Loading, queued, stale, partial, and failed data are
   never presented as final.
10. **Never become lending software.** UI language and data structures follow
    canonical collection-domain terms.

## 4. Users, Roles, and Scope

### 4.1 Supported personas

| Persona | Primary jobs | Default scope |
|---|---|---|
| Super Admin | Tenant lifecycle, platform health, approved support and security operations | Platform metadata; no tenant financial data by default |
| Business Owner | Full business operations, workforce, policy, reporting, exports, security oversight | All branches in one selected business |
| Branch Manager | Daily branch operations, assignments, customer administration, supervised exceptions | Assigned branches |
| Accountant | Financial history, reconciliation, expenses, reports, approved exports | Authorized business/branches |

“Branch Manager” is a presentation label for the canonical `Manager` role. It
must not create a second authorization role. A user may have memberships in
multiple businesses, but every request operates in one explicit
`X-Business-ID` context.

### 4.2 Scope behavior

- Business selection is required before tenant data loads.
- Branch selection supports `All permitted branches` only when permission
  allows multi-branch scope.
- Branch, period, collector, and status scopes persist in the URL when safe so
  views can be bookmarked.
- Scope changes cancel obsolete requests, clear selected rows, refetch data,
  and announce the new context.
- A user cannot broaden scope by editing a URL or request.
- Entity pages outside the current authorized scope return a permission-safe
  not-found state; they do not reveal existence.
- Super Admin tenant access uses a separate break-glass workflow with ticket,
  reason, time limit, MFA, approval, prominent banner, and enhanced audit.

## 5. Information Architecture

### 5.1 Tenant administration sitemap

```text
Admin
├── Dashboard
│   ├── Overview
│   └── Widget configuration
├── Operations
│   ├── Today's collections
│   ├── Pending collections
│   ├── Missed and partial
│   ├── Collection history
│   ├── Collection calendar
│   ├── Assignments
│   └── Approval queue
├── Customers
│   ├── Customer list
│   ├── Customer detail
│   ├── Add or edit customer
│   ├── Collection plans
│   ├── Documents and notes
│   ├── Payment history
│   └── Import and export jobs
├── Reports
│   ├── Daily
│   ├── Weekly
│   ├── Monthly
│   ├── Collector performance
│   ├── Customer outstanding
│   ├── Cash flow
│   ├── Expenses
│   └── Export center
├── Workforce
│   ├── Users
│   ├── User detail
│   ├── Roles and permissions
│   ├── Login history
│   └── Device sessions
├── Business
│   ├── Profile
│   ├── Branches
│   ├── Office settings
│   ├── Working hours
│   ├── Collection rules
│   └── Payment methods
├── Notifications
│   ├── Inbox
│   ├── Push campaigns
│   ├── SMS templates
│   ├── Email templates
│   ├── In-app templates
│   └── Delivery history
├── Audit and logs
│   ├── User activity
│   ├── Record changes
│   ├── Login and failed attempts
│   ├── Data export logs
│   └── System events
└── Settings
    ├── Company details
    ├── Branding and themes
    ├── Taxes
    ├── Payment gateway
    ├── Backup and restore
    ├── Security policies
    ├── API keys
    ├── Personal preferences
    └── About and privacy
```

### 5.2 Platform sitemap

```text
Platform Control Plane
├── Platform overview
├── Businesses
│   ├── Business metadata
│   ├── Subscription/status
│   └── Approved support access
├── Security operations
│   ├── Alerts
│   ├── Break-glass requests
│   └── Session/device actions
├── System health
│   ├── API and worker health
│   ├── Queue health
│   └── Version/adoption
├── Global configuration
└── Platform audit
```

The platform control plane is a separately routed and visibly distinct
experience. It does not reuse a tenant Owner session to imply platform access.

## 6. Navigation Structure

### 6.1 Desktop shell

- Persistent left navigation: 256 dp expanded or 80 dp collapsed.
- Top bar: page title/breadcrumb, business and branch scope, date/period when
  relevant, global search, notifications, help, and account menu.
- Content: maximum 1440 dp dashboard width; tables may use the available
  viewport with pinned identifiers and horizontal overflow.
- Context bar: shown beneath the top bar when filters, freshness, approval
  state, or break-glass mode require persistent visibility.
- Sidebar sections are permission filtered but stable in order.

### 6.2 Tablet shell

- 600–839 dp: navigation rail plus full-width content.
- 840–1199 dp: collapsible rail/drawer; list-detail where space permits.
- Filters move from a side panel to a modal side sheet below 840 dp.
- Bulk action bars remain reachable without covering table pagination.
- Critical dialogs use at most 640 dp width and remain within safe areas.

### 6.3 Route and URL contract

Canonical route families:

```text
/admin/dashboard
/admin/operations/{view}
/admin/customers
/admin/customers/{customerId}/{tab?}
/admin/reports/{reportType}
/admin/workforce/users
/admin/workforce/users/{userId}/{tab?}
/admin/business/{section}
/admin/notifications/{section}
/admin/audit/{logType}
/admin/settings/{section}
/platform/{section}
```

List state uses validated query parameters for filters, sort, cursor/page view,
and date range. Sensitive tokens, document URLs, customer contact details, and
free-form notes never appear in URLs.

### 6.4 Global search

Global search opens with keyboard shortcut `/` except while typing. It searches
only permitted resources and separates results by Customers, Users,
Collections, and Reports. Search:

- starts after 2 characters with 250 ms debounce;
- shows recent permitted destinations before input;
- provides keyboard traversal and result counts;
- highlights matching non-sensitive fields;
- never reveals inaccessible or cross-tenant records;
- logs bulk/enumeration-like behavior server-side without logging raw sensitive
  queries.

## 7. Shared Page Anatomy

Every operational page uses:

1. breadcrumb when depth is greater than one;
2. page title and plain-language purpose;
3. current business/branch scope;
4. primary action when authorized;
5. freshness/finality indicator;
6. filters and active-filter summary;
7. main content with loading, empty, error, and permission states;
8. pagination or bounded continuation;
9. contextual help and audit metadata where relevant.

Money always includes currency. Dates use business timezone with timezone shown
in reports/exports. Counts and totals state whether soft-deleted, voided,
pending, partial, or filtered records are included.

## 8. Dashboard

### 8.1 Page objective

Answer: What was expected, what was collected, what remains, who needs
attention, and how trustworthy/fresh are these figures?

### 8.2 Default layout

```text
┌ Scope / date / freshness ─────────────────────────────────────┐
│ KPI: Today │ Pending │ Customers │ Collectors │ Outstanding  │
├ Monthly collection trend ───────┬ Collection success rate ───┤
│                                 │ Status distribution         │
├ Operational exceptions ─────────┼ Recent activity ────────────┤
│                                 │ Notifications               │
└ Quick actions / saved report shortcuts ───────────────────────┘
```

### 8.3 Widget catalog

| Widget | Required content | Drill-down |
|---|---|---|
| Today’s Collections | Expected, received, remaining, count, finality | Today worklist with matching scope |
| Pending Collections | Pending/partial/overdue counts and amount | Pending list |
| Total Customers | Active and total visible customers | Customer list |
| Active Collectors | Active today, assigned, no-activity count | Workforce filtered to collectors |
| Outstanding Amount | Current expected remainder; definition link | Customer outstanding report |
| Monthly Revenue | Use label “Monthly collections” unless revenue accounting is explicitly defined | Monthly report |
| Collection Success Rate | Completed eligible Occurrences ÷ eligible Occurrences; exclusions visible | Filtered daily/monthly report |
| Recent Activities | Actor, action, target, time, result | Authorized activity detail |
| Notifications | Unread, security, operational counts | Notification inbox |
| Cash position | Recorded inflow/outflow only; reconciliation status | Cash flow report |
| Sync/processing health | Delayed jobs, stale reports, import/export failures | Relevant job center |

“Outstanding Amount” is an operational expected remainder, not a loan balance.
“Monthly revenue” is not shown unless an approved accounting definition exists;
the safe default label is “Monthly collections”.

### 8.4 Widget configuration

- Owner and Manager may arrange widgets within their own view; only Owner may
  set a tenant default.
- Available widgets are filtered by permission.
- Users can add, remove, reorder, resize within supported spans, reset to
  default, and save named layouts.
- Required security/freshness banners cannot be removed.
- Compact tablet layout ignores custom column position but preserves order.
- Configuration changes use versioning to prevent last-write loss.
- Each widget has a defined minimum/maximum span, refresh policy, loading state,
  and accessible text/table alternative.

### 8.5 Dashboard states and acceptance

- Initial skeleton preserves final layout.
- One widget failure does not fail the dashboard.
- Cached data shows “Updated {time}” and an explicit stale banner.
- No-data states distinguish new business, filtered zero, and processing.
- Every number links to matching records or a definition.
- Default dashboard becomes usable within 2 seconds at p95 after shell load;
  secondary charts may load progressively.

## 9. Workforce and User Management

### 9.1 User list

Columns:

- name and verified identifier;
- employee/collector code where applicable;
- role bundle;
- assigned branch(es);
- status: invited, active, disabled, locked, removed;
- last successful login;
- trusted/active session count;
- last activity;
- row actions.

Filters cover role, status, branch, invitation state, session risk, and last
activity. Search uses name, employee code, and verified email/phone according
to permission. Default sort is active status then name.

Bulk operations are limited to branch assignment, resend invitation, disable,
and export of non-sensitive workforce metadata. Bulk role elevation and
password reset are prohibited.

### 9.2 Add user workflow

1. Enter identity and verified contact destination.
2. Link or create employee record.
3. Select canonical role bundle.
4. Select permitted branches and assignment limits.
5. Review effective permissions and policy warnings.
6. Confirm invitation with step-up authentication if the role is privileged.
7. Show invitation status and expiry without exposing a credential.

Duplicate identifiers, cross-business membership, last-Owner removal, and
privilege escalation receive specific safe validation. The creator cannot grant
permissions above their own delegable boundary.

### 9.3 User detail

Tabs:

- **Overview:** identity, status, employee/branch relationship, effective roles,
  invitation state, created/last activity.
- **Roles & scope:** role bundle, branch scope, effective permission preview,
  pending changes.
- **Assignments:** current and scheduled customer/route assignments.
- **Login history:** successful/failed attempts, time, approximate location,
  device, risk/result.
- **Devices & sessions:** active/revoked/expired sessions with device trust and
  last activity.
- **Activity:** permission-filtered audit timeline.

### 9.4 Edit and disable

- Identity, role, branch, and status changes are separate commands.
- Disabling requires a reason and shows affected assignments/sessions.
- Disable revokes sessions, blocks new login, and preserves historical actor
  identity.
- Customer assignments must be transferred or explicitly queued for transfer.
- The last active Owner cannot be disabled or demoted without an approved
  ownership-transfer workflow.
- Re-enable is separately authorized and audited.

### 9.5 Password reset

Admin-triggered reset sends a time-limited recovery challenge; it never displays
or sets a reusable password. The UI:

- identifies delivery channel without fully revealing it;
- requires reason and step-up based on risk/role;
- offers “revoke existing sessions” according to policy;
- provides identical safe success messaging;
- logs requester, target, reason, channel, and outcome.

### 9.6 Device sessions

Show device label, platform/browser, trust state, first/last activity,
approximate location, session creation, idle/absolute expiry, and current
session marker. Authorized users may revoke one or all sessions. Revocation is
idempotent and current-session revocation redirects to login after confirmation.

## 10. Roles and Permission Administration

The system starts with canonical role bundles. Custom roles may be introduced
only after the API permission catalog and security maximum boundaries support
them.

The permission editor groups permissions by Customers, Collections, Reports,
Workforce, Business, Notifications, Security, and Audit. It shows:

- permission code and plain-language consequence;
- read/create/update/delete/approve/export distinction;
- allowed scope;
- dependencies and incompatible combinations;
- effective member count;
- pending impact before save.

Changing a privileged role requires step-up authentication, reason, optimistic
concurrency, session-security-version update when required, and audit. No role
may bypass tenant, branch, ownership, property, entity-state, or separation-of-
duties checks.

## 11. Business Management

### 11.1 Business profile

Fields:

- legal/display name;
- business code;
- registered/contact address;
- primary contacts;
- business timezone;
- base currency;
- locale;
- status;
- brand assets;
- data-retention and support contacts.

Changing currency or timezone after financial records exist requires an
impact-review workflow and may be prohibited. Existing records retain their
original currency and UTC timestamps.

### 11.2 Branch management

List and detail include branch code/name, address, timezone override if allowed,
working hours, Manager, active staff, active customers, status, and created/
updated metadata.

Actions:

- add branch;
- edit mutable profile;
- activate/deactivate;
- assign Manager/staff;
- transfer customers and open assignments;
- review branch-specific rules.

Deactivation requires zero unresolved assignments or an approved transfer plan.
Historical records remain linked to the original branch.

### 11.3 Office settings and working hours

- working days and opening/closing times;
- holiday calendar;
- collection-day exceptions;
- end-of-day cutoff;
- business-date rollover;
- locale/timezone display;
- receipt numbering/display policy.

The preview shows how the next 14 business dates and cutoffs resolve. Changes
state their effective date and do not retroactively rewrite Occurrences.

### 11.4 Collection rules

Configurable only where the domain contract permits:

- supported schedule frequencies;
- partial collection policy;
- missed/skip reasons;
- grace/follow-up presentation;
- adjustment/void approval thresholds;
- collector assignment rules;
- receipt requirements;
- offline operating limits;
- reconciliation requirements.

The page displays effective tenant, branch, and role policy and identifies the
source of inherited values. Rule changes are versioned and effective-dated.

### 11.5 Payment methods

Manage allowed recording methods such as cash, UPI, bank transfer, card, or
other approved method. Each method has display name, code, active dates,
reference requirement, receipt rule, and reconciliation behavior.

Enabling a method records receipt information; it does not claim Vasool OS
processed or settled the payment.

## 12. Customer Management

### 12.1 Customer list

Default columns:

- customer identity/code;
- phone/contact summary;
- branch and assigned Collector;
- active Collection Plan;
- next expected date/amount;
- pending amount and status;
- last Collection;
- sync/update freshness;
- row actions.

Filters:

- active/inactive;
- branch;
- Collector;
- plan frequency/status;
- pending/partial/overdue;
- next expected date;
- created/updated range;
- missing contact/document flags.

Users can save personal views. Owners may publish tenant views. Column
customization never allows display of fields the user lacks permission to read.

### 12.2 Customer detail

Header shows customer identity, lifecycle status, code, branch, assignment,
quick contact actions when allowed, and primary authorized actions.

Tabs:

| Tab | Content |
|---|---|
| Overview | Contact/address, next Occurrence, pending summary, active plan, assigned Collector, recent activity |
| Collection Plan | Schedule expectation, effective dates, generated Occurrences, change history |
| Payment History | Collections, partials, missed outcomes, voids, Adjustments, receipts, running operational remainder |
| Documents | Type, verification status, expiry, uploader, scan/download audit |
| Notes | Categorized notes, visibility, author, timestamps, history |
| Activity | Customer-related audit timeline |

The interface uses **Collection Plan**, never “Loan Information”. If legacy
source data uses lending labels, import mapping must translate only after
business approval; the Admin Panel must not expose interest, principal, EMI, or
credit concepts.

### 12.3 Add and edit customer

Sections:

1. identity;
2. contacts;
3. addresses;
4. branch and assignment;
5. Collection Plan;
6. notes/documents;
7. review.

The form supports save-and-continue only after server validation; web drafts may
be held in memory or encrypted short-lived browser storage according to the
security ADR. Duplicate detection shows permitted matching attributes without
exposing inaccessible records. Editing uses ETag/`If-Match`; a `412` opens a
safe comparison and reload workflow.

### 12.4 Collection Plan management

Display amount, currency, frequency, start/end rules, expected dates, status,
assignment, creation source, and version history. Modifying a plan:

- never changes historical Occurrences or Collections;
- previews future Occurrences affected;
- requires effective date and reason;
- closes/replaces the previous plan version;
- warns about open pending Occurrences;
- creates audit evidence.

### 12.5 Documents and notes

Documents use allowlisted type, extension, MIME signature, and size. Upload
progress, malware-scan state, failed scan, expiry, and retry are visible.
Downloads use short-lived authorization and are audited.

Notes identify author, category, visibility, and edit history. Sensitive notes
require separate permission. Notes cannot replace a structured missed,
adjustment, or approval reason.

### 12.6 Bulk import

Workflow:

1. download a versioned template;
2. upload CSV/XLSX within policy limit;
3. validate file and scan for malware;
4. map columns to approved fields;
5. preview valid, warning, duplicate, and rejected rows;
6. resolve errors without losing valid work;
7. confirm scope and idempotency key;
8. run asynchronously;
9. review row-level results and downloadable error file;
10. audit requester, file fingerprint, counts, and outcome.

Import never creates Collections or rewrites history. It may create customer
profiles and approved future Collection Plans only. Re-uploading the same
confirmed job is idempotent.

### 12.7 Customer export

Export requires explicit fields, filters, purpose/reason, format, and
step-up/approval according to policy. The confirmation shows row estimate,
sensitive fields, retention, watermark, and expiration. Generation is
asynchronous; the signed download expires and every generation/download is
audited.

## 13. Collection Management

### 13.1 Today’s Collections

The worklist groups or filters by branch, Collector, route/assignment, and
status. Columns:

- Customer;
- expected amount;
- received/effective amount;
- remaining;
- status;
- expected/recorded time;
- Collector;
- method/reference;
- sync/finality;
- exception/approval.

Summary totals reconcile to visible filters. Selecting a summary segment applies
the exact matching filter.

### 13.2 Pending Collections

Pending is a projection of unresolved Occurrences, not a separate financial
fact. Views include pending, partial, overdue, deferred, and disputed where
supported. Each row links to the authoritative Occurrence and Collection
history.

### 13.3 Missed and partial

The exception view shows reason, next action/date, previous attempts, remaining
amount, assignment, and actor. An operator may:

- update permitted follow-up metadata;
- reassign;
- request or perform an authorized resolution;
- view audit history.

A missed outcome does not create a zero-value Collection. Partial payment
preserves the received Collection and outstanding remainder.

### 13.4 Collection history and detail

Collection detail displays:

- immutable original receipt facts;
- effective status/value after authorized Adjustments;
- Customer, Occurrence, Plan, branch, Collector, and device;
- method/reference/receipt;
- timestamps in UTC and business timezone;
- sync/idempotency identifiers where authorized;
- notes and full audit chain.

Mutable metadata is clearly separated from immutable financial fields. Void or
Adjustment requires reason, permission, current version, and approval when
policy requires. The creator cannot self-approve where separation of duties
applies.

### 13.5 Payment approval queue

Only shown when tenant policy requires approval. Queue items show requested
change, original/effective values, requester, reason, risk/threshold, evidence,
age, and assigned approver.

Approvers may approve, reject with reason, or request information. They cannot
edit the requested values in the approval action. Stale-version requests must
be re-evaluated.

### 13.6 Collector assignment

Assignment supports individual and bounded bulk transfer by Customer or future
Occurrence. The preview shows:

- source/destination Collector;
- affected branch;
- affected customers/open Occurrences;
- effective date;
- conflicts and out-of-branch items;
- workload before/after.

Historical Collection attribution never changes. Assignment changes are
audited and notify affected Collectors.

### 13.7 Collection calendar

Month/week/day views show expected, completed, partial, pending, and exception
counts. Color is paired with labels/icons. Calendar cells summarize; selecting
a day opens a list. Large volumes aggregate rather than render thousands of
events. Business timezone and holiday rules are visible.

## 14. Reports and Exports

### 14.1 Shared report contract

Every report includes:

- name and definition;
- business/branch/Collector/customer scope;
- period and business timezone;
- generated-at time and data watermark;
- final/provisional/partial status;
- filters and exclusions;
- currency and rounding rules;
- KPI summary;
- accessible chart/table;
- row drill-down;
- export action if permitted.

Filters are applied only after explicit confirmation when they materially alter
a large report. Report URLs contain identifiers and non-sensitive filters only.

### 14.2 Report catalog

| Report | Purpose | Core measures |
|---|---|---|
| Daily | Reconcile daily expectations and receipts | Expected, collected, remaining, count, status, method |
| Weekly | Compare ISO week performance | Same measures grouped Monday–Sunday |
| Monthly | Review monthly trend | Collections, pending, success rate, exceptions |
| Collector Performance | Operational workload and outcomes | Assigned, visited/recorded, completed, partial, pending; no coercive ranking |
| Customer Outstanding | Explain unresolved expected amounts | Customer, Occurrences, expected, received, remaining, age |
| Cash Flow | Recorded inflow and approved expenses | Collections by method, expenses, net recorded flow, reconciliation |
| Expense | Review business expenses | Category, amount, date, branch, submitter, approval, receipt |

Collector Performance must not incentivize unsafe or coercive behavior. It
excludes unassigned work and discloses changes in assignment and working days.

### 14.3 Export formats

- PDF: presentation snapshot with title, filters, watermark, page numbers, and
  definitions.
- XLSX: typed cells, frozen header, filters, separate metadata/definitions
  sheet, no executable formulas from user data.
- CSV: UTF-8 with explicit locale-neutral machine values and formula-injection
  protection.

Exports are asynchronous. The Export Center shows queued, processing, ready,
expired, failed, and revoked jobs; requester; scope; format; timestamps; size;
expiry; approval; download count; and retry eligibility.

## 15. Notifications

### 15.1 Inbox

The inbox provides category, severity, unread state, time, safe summary, and
authorized destination. Categories include operational, report/export,
security, system, and account. Notification content avoids sensitive customer
or amount data when it may appear on shared screens.

### 15.2 Template management

Push, SMS, email, and in-app templates include:

- immutable key and channel;
- locale;
- subject/title/body;
- allowlisted variables with sample-safe preview;
- consent/purpose category;
- active version and effective dates;
- test-send to an approved destination;
- approval and publication status;
- delivery constraints and quiet hours.

Templates never accept arbitrary HTML/script or unbounded variables. Sensitive
variables are prohibited from lock-screen push content.

### 15.3 Campaign/send workflow

1. choose approved purpose/template;
2. define permission-safe audience;
3. preview estimated recipients and exclusions;
4. select schedule/quiet-hour behavior;
5. send a test;
6. require approval for bulk or sensitive sends;
7. schedule/send asynchronously;
8. monitor delivery, failure, opt-out, and provider status;
9. retain audit evidence.

Recipient lists are not downloadable from the campaign builder unless separate
export permission is granted.

## 16. Settings

### 16.1 Company details, branding, and themes

Company detail edits reuse Business Profile. Branding permits logo, approved
color accents, receipt/report identity, and login-side illustration where
supported. Tenant branding cannot override status/error semantics, contrast,
focus, typography, or security banners.

### 16.2 Taxes

Tax settings are future-ready and disabled until jurisdiction, calculation,
invoice, retention, and reporting requirements are approved. The UI must not
infer tax liability. Enabling taxes requires a versioned backend contract and
legal/product review.

### 16.3 Payment gateway

Payment gateway is future scope. A future page separates public configuration
status from write-only secrets, displays provider/webhook health without secret
values, requires step-up authentication, and audits every change. No gateway
UI is exposed before payment-processing scope is approved.

### 16.4 Backup and restore

Owners see backup policy, last successful backup, retention, restore-test
status, and incident contact—not raw backup files. Restore is an operational
runbook requiring approval and environment safeguards; it is not a one-click
tenant UI action.

### 16.5 Security policies

Configurable within platform minimums:

- session idle and absolute timeout;
- MFA requirements by role;
- trusted-device policy;
- password/recovery policy presentation;
- export step-up/approval;
- Adjustment/void approval thresholds;
- offline duration for Field Collectors;
- notification and security-alert destinations.

The page shows platform minimum, tenant value, effective value, affected users,
and enforcement timing. Weakening below platform minimum is impossible.

### 16.6 API keys

API keys are future-ready. Keys are service identities, not user-session
substitutes. Creation requires name, purpose, scopes, environment, expiry,
network restrictions where supported, owner, and step-up. Secret material is
shown once, never retrievable, stored hashed, rotatable with overlap, and fully
audited.

### 16.7 Personal preferences

Theme, language, timezone display, table density, dashboard layout, and
notification preferences are personal settings. They do not alter business
facts or security policy.

## 17. Audit and Logs

### 17.1 Shared log behavior

Logs are append-only views. Filters include time, actor, action/category,
target type/ID, branch, device/session, result, risk/severity, and request
correlation ID. Values are permission filtered and sensitive before/after
fields are redacted.

Every event detail states:

- what happened;
- actor and acting role;
- business/branch scope;
- target;
- time;
- device/session/request identifiers;
- success, denial, or failure;
- reason where safe;
- field-level before/after diff where authorized;
- related approval/export/security events.

### 17.2 Log views

| View | Content |
|---|---|
| User Activity | Customer, collection, assignment, settings, notification, and workforce actions |
| Login History | Success/failure, risk result, device, approximate location, challenge, lockout |
| Record Changes | Versioned field diffs, voids, Adjustments, soft deletes, restore actions |
| Failed Login Attempts | Aggregated attempts, lockouts, blocked sources, alert state; privacy-safe identifiers |
| Data Export Logs | Request, approval, scope, fields, format, generation, download, expiry/revoke |
| System Events | Worker/job failures, migrations, configuration, backup/restore, integration health |

Audit export requires separate permission and is itself audited. Search results
are bounded; wildcard enumeration and unrestricted full-history download are
not supported.

## 18. Permission Matrix

Legend: `A` all tenant scope, `B` assigned branch scope, `R` read-only,
`P` policy/approval or break-glass required, `Own` own records/session,
`—` unavailable.

| Admin capability | Super Admin | Business Owner | Branch Manager | Accountant |
|---|---:|---:|---:|---:|
| Platform overview/configuration | A | — | — | — |
| Tenant lifecycle metadata | A | — | — | — |
| Access tenant customer/financial data | P | A | B | A/B |
| Dashboard | P | A | B | A/B |
| Manage dashboard tenant default | — | A | — | — |
| View users | P | A | B | R |
| Add/edit/disable users | P | A | B within delegable roles | — |
| Assign roles | P | A | Limited/B | — |
| Reset another user’s password | P | A | B/P | — |
| Review devices/sessions | P | A | B | Own |
| Manage business profile | — | A | B/limited | R |
| Manage branches | — | A | B/limited | R |
| Manage collection rules/methods | — | A | B/limited | R |
| Create/update customers | — | A | B | — |
| Soft-delete customers | — | A | P | — |
| Read customer profiles/history | P | A | B | A/B |
| Read sensitive documents/notes | P | A | B | P |
| Import customers/plans | — | A | P/B | — |
| Export customer data | P | A/P | P | P |
| View today/pending/history | P | A | B | A/B |
| Record a Collection | — | A | B | — |
| Void/approve Adjustment | P | A subject to separation | P | P |
| Assign Collectors | — | A | B | R |
| View reports | P | A | B | A/B |
| Export reports | P | A/P | P | P |
| Manage expenses | — | A | B | A/B |
| Manage notification templates | P | A | Limited | — |
| Send bulk notifications | P | A/P | P/B | — |
| Manage security policies/API keys | P | A | — | — |
| View audit logs | P | A | B/limited | Financial scope |
| View platform system events | A | — | — | — |

This matrix defines maximum product visibility. Exact permission codes remain
the API enforcement contract. The frontend must request capabilities/effective
permissions rather than infer them from a role name.

## 19. API Mapping

All paths below are under `/api/v1`. Requests carry JWT authorization and
explicit tenant context where required. The server, not the UI, is the final
authorization authority.

### 19.1 Contracted API coverage

| Admin capability | Current operation(s) | Notes |
|---|---|---|
| Login/session | `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout` | Refresh rotation and safe unauthorized handling |
| Profile | `GET /auth/profile`, `PUT /auth/profile`, `POST /auth/change-password` | ETag for profile update |
| Customer list/detail/create/edit/delete | `GET/POST /customers`, `GET/PUT/DELETE /customers/{id}` | Cursor pagination, search, ETag, soft delete |
| Customer search/history | `GET /customers/search`, `GET /customers/history` | Permission-filtered |
| Today/pending/history | `GET /collections/today`, `GET /collections/pending`, `GET /collections/history` | Operational and historical views |
| Record/update Collection | `POST /collections`, `PUT /collections/{id}` | Idempotency and immutable financial fields |
| Partial/missed | `POST /collections/partial-payment`, `POST /collections/missed-payment` | Structured outcomes |
| Dashboard | `GET /dashboard/summary`, `GET /dashboard/charts`, `GET /dashboard/recent` | Scope, watermark, finality |
| Daily/weekly/monthly/customer reports | `GET /reports/{daily|weekly|monthly|customer}` | Bounded ranges |
| Export | `GET /reports/export` | Existing v1 asynchronous job trigger |
| Settings | `GET /settings`, `PUT /settings` | Typed approved keys, ETag |
| User inbox | `GET /notifications`, `PUT /notifications/read` | Own notifications only |

### 19.2 Required contract additions

The following admin features are specified but are not present in the current
OpenAPI contract. They must not be simulated with unrelated endpoints or direct
database access. Before frontend implementation, the API Specification and
OpenAPI must add reviewed operations with permissions, pagination, examples,
audit rules, concurrency, errors, and rate limits.

| Contract group | Required resources/actions |
|---|---|
| Workforce | users, invitations, employees, status, roles, effective permissions, branch memberships |
| Sessions/security | login-history, devices, session list/revoke, password-reset initiation, MFA status/challenge |
| Businesses | business profile, branches, hours, holidays, collection rules, payment methods |
| Customer extensions | documents, signed upload/download, notes, plan versioning, import jobs, import templates |
| Collection operations | assignments, approval requests, Adjustments, calendar aggregation, reconciliation |
| Reports | collector performance, outstanding, cash flow, expenses, export job status/download/revoke |
| Notifications admin | templates, versions, audience estimates, campaigns, approvals, delivery history |
| Audit | audit-event search/detail/export and security-event views |
| Platform | tenant lifecycle metadata, platform health, break-glass requests/approval/expiry |
| Settings extensions | branding assets, security policy, backup status, future gateway/tax/API-key resources |
| UI preferences | dashboard layouts, saved views, table preferences |

### 19.3 Proposed resource naming for contract review

These names reserve consistent intent; they are not active API contracts:

```text
/users, /users/{id}, /users/{id}/roles, /users/{id}/status
/users/{id}/password-reset, /sessions, /sessions/{id}/revoke
/roles, /permissions, /employees
/business, /branches, /business-hours, /collection-rules, /payment-methods
/customers/{id}/plans, /customers/{id}/documents, /customers/{id}/notes
/customer-imports, /customer-exports
/assignments, /adjustment-requests, /approval-requests, /reconciliations
/expenses, /report-exports
/notification-templates, /notification-campaigns, /notification-deliveries
/audit-events, /security-events
/dashboard-layouts, /saved-views
/platform/businesses, /platform/break-glass-requests, /platform/health
```

Bulk commands use asynchronous jobs where execution may exceed a normal request
budget. Mutations use idempotency and version preconditions according to the
canonical API standard.

## 20. Wireframe Descriptions

### 20.1 List page

```text
┌ Breadcrumb / Title                              Primary action ┐
│ Scope + freshness                                               │
│ Search  Filter  Saved view  Columns               Export       │
│ Active filter chips + result count                             │
├ Select │ Primary identity │ Operational fields │ Status │ ⋮ ──┤
│ rows with pinned identity, sortable headers, row actions        │
├ Bulk action bar when selected                                  │
└ Count / page controls / continuation                           ┘
```

The first cell remains visible during horizontal scroll. Row click opens
detail; interactive cells do not trigger the row action. Selection announces
count and available actions.

### 20.2 Detail page

```text
┌ Back / identity / status                  Authorized actions ┐
│ Scope, version, updated time, freshness                      │
├ Overview │ History │ Documents │ Notes │ Activity            │
│ Summary cards                                                │
│ Main detail sections                    Context/audit panel   │
└ Related records / pagination                                ┘
```

On tablet the context panel moves below content. Deep-linked tabs retain access
checks and load independently.

### 20.3 Form page

```text
┌ Back / Add or Edit entity                                  ┐
│ Step/section navigation                                     │
├ Labels + inputs + supporting text ───── Context preview ────┤
│ Inline validation and conflict messages                     │
└ Cancel                         Save draft / Review / Submit ┘
```

The first invalid field receives focus after an error summary. Unsaved-change
navigation prompts only when values differ from the last saved version.

### 20.4 Report page

```text
┌ Report title / definition                   Export ┐
│ Scope / period / group-by / status / watermark     │
├ KPI cards ─────────────────────────────────────────┤
│ Accessible chart              Insight/legend       │
├ Data table / drill-down / pagination ──────────────┤
└ Definitions / exclusions / generated metadata      ┘
```

### 20.5 Audit page

```text
┌ Audit view / immutable notice                       ┐
│ Time, actor, action, target, result, advanced filters│
├ Event list/table ───────────────── Detail drawer ────┤
│ Timestamp, actor, action, target, result             │
│                                       before/after   │
│                                       correlation    │
└ Bounded pagination / controlled audit export         ┘
```

## 21. Component Inventory

### 21.1 Shell and navigation

- application shell;
- expanded/collapsed sidebar;
- navigation rail and modal drawer;
- top app bar;
- breadcrumb;
- business/branch scope switcher;
- period selector;
- global search/command dialog;
- notification and account menus;
- break-glass and stale-data banners.

### 21.2 Data display

- KPI/stat card;
- configurable widget frame;
- line, bar, donut, and accessible data-table chart;
- server-data table;
- compact card list;
- status chip;
- avatar/identity cell;
- currency/date/relative-time display;
- definition tooltip;
- freshness/finality indicator;
- timeline and field-diff viewer;
- calendar aggregate cell.

### 21.3 Inputs and filters

- text/search/password/amount/date inputs;
- select, combobox, multi-select, checkbox, radio, switch;
- date and date-range picker;
- filter bar and filter side sheet;
- active filter chips;
- saved-view selector;
- column chooser;
- file upload/drop zone;
- role/permission tree;
- schedule/hours editor;
- reason and approval fields.

### 21.4 Actions and feedback

- primary, secondary, outlined, text, icon, destructive, and loading buttons;
- row and bulk action menus;
- confirmation, destructive, step-up, and conflict dialogs;
- side sheet/detail drawer;
- snackbar and inline alert;
- skeleton, progress, empty, error, permission, stale, and retry states;
- export/import job status;
- success receipt/confirmation.

All components implement the Design System state matrix, semantic tokens, focus
behavior, touch targets, reduced motion, and text scaling.

## 22. Responsive Layout Rules

| Width | Navigation | Content behavior |
|---|---|---|
| 600–839 dp | Rail | One primary column; cards/lists replace nonessential table columns |
| 840–1199 dp | Collapsible rail/drawer | 8–12 column content; list-detail selectively |
| 1200–1599 dp | Expanded sidebar | 12-column grid; persistent filters where useful |
| 1600+ dp | Expanded sidebar | Centered/max-width dashboard; wider tables, no uncontrolled stretching |

- The Admin Panel supports 600 dp and above. Below 600 dp, show an intentional
  unsupported-width message with safe sign-out and “Use a larger screen”;
  do not squeeze privileged workflows into a phone layout.
- At 600–839 dp, tables retain identity/status/actions and move secondary fields
  into row detail.
- At 840 dp, list-detail becomes available when both panes remain useful.
- At 1200 dp, filters may persist beside content.
- Forms remain at most 640 dp wide; pair fields only when semantically related.
- Dialogs do not exceed the viewport; complex bulk/approval workflows use full
  pages instead.
- Touch targets remain 48 × 48 dp on tablets. Desktop compact density never
  falls below 44 dp rows.
- Browser zoom to 200% reflows without hiding actions or requiring two-
  dimensional page scrolling except inside data tables.
- Sticky headers/actions cannot cover focus, validation, snackbar, or the last
  content row.

## 23. Loading, Empty, Error, and Conflict Guidelines

### 23.1 Loading

- Show the shell immediately after session validation.
- Skeletons match expected content and stop when data/error arrives.
- Preserve existing content during filter refresh with a visible updating state.
- Long jobs return a job receipt and leave the page safely.
- Never disable the entire shell for one widget or background job.

### 23.2 Empty

| Empty reason | Message/action |
|---|---|
| New business | Explain first setup step and offer authorized action |
| No result for filters | Show active filters and Clear filters |
| No permission | Explain access limitation without revealing data |
| Processing | Show job status and expected next update |
| No activity in period | State exact period/scope and offer another period |
| Feature not configured | Link to configuration if permitted |

### 23.3 Errors

- Inline field errors state cause and recovery.
- Page errors preserve filters and offer Retry.
- `401` attempts one safe refresh; failure signs out and preserves no sensitive
  page content.
- `403` shows permission-safe guidance and no inaccessible identifiers.
- `404` does not disclose whether an out-of-scope entity exists.
- `409` explains business conflict and offers the permitted next action.
- `412` shows the record changed, supports reload/comparison, and never
  overwrites automatically.
- `429` shows bounded retry timing without repeated automatic requests.
- `5xx` includes a support-safe correlation ID, not stack traces.

### 23.4 Partial and stale data

Widget/page failures are isolated. A watermark and finality label accompany
cached, lagging, partially aggregated, or provisional data. Exports cannot be
presented as final if their source report is partial.

### 23.5 Optimistic concurrency

Editing loads a version/ETag and submits `If-Match`. When stale:

1. stop the mutation;
2. preserve the user’s proposed values;
3. fetch the current authorized version;
4. show field-level differences for mutable non-sensitive fields;
5. allow discard/reapply where domain policy permits;
6. require a new explicit submission.

Financial conflicts never offer client-wins or arbitrary merge.

## 24. Security and Privacy Requirements

- HTTPS only; secure, HttpOnly, SameSite cookie transport is preferred for web
  refresh tokens when the backend architecture supports CSRF protection.
- Access tokens remain short-lived and are not persisted in localStorage.
- Session expiry warns only when useful and never extends a privileged session
  without valid reauthentication.
- Owner and Super Admin require phishing-resistant MFA; Manager and Accountant
  use step-up for exports, role changes, security policy, and financial
  approvals according to the Security Architecture.
- Authorization is checked on route entry, query, action rendering, submission,
  and server response.
- Every tenant request includes explicit business context.
- Sensitive pages prevent unintended caching; logout clears in-memory tenant
  state, query caches, workers, and broadcast channels.
- Free-form analytics, logs, URLs, browser titles, and notifications exclude
  customer PII and secrets.
- CSV/XLSX exports defend against formula injection.
- Uploaded files use signed operations, type/size validation, malware scan, and
  private storage.
- Copy-to-clipboard is avoided for sensitive fields and always user initiated.
- Idle/shared-screen privacy hides sensitive content after session lock.
- State-changing requests implement CSRF defense when cookie authentication is
  used.
- Content Security Policy, frame-ancestors, HSTS, MIME sniffing protection,
  referrer policy, and dependency integrity are deployment requirements.

## 25. Accessibility and Localization

The panel conforms to WCAG 2.2 AA and the Vasool OS Design System.

- Full keyboard operation with logical order, skip link, visible 3 px focus,
  focus restoration, and no keyboard traps.
- Data tables expose header relationships, sort state, selection, count, and
  captions.
- Charts include textual insight and an equivalent data table.
- Dynamic updates use restrained live-region announcements.
- Dialog names/descriptions and initial focus reflect the task.
- Errors include an error summary and linked field messages.
- Status, risk, and series never rely on color alone.
- Text contrast, non-text contrast, target size, reduced motion, 200% zoom, and
  high-contrast mode follow the Design System.
- English and Tamil architecture supports translated navigation, labels,
  validation, dates, numbers, currency, pluralization, and export metadata.
- User-entered names/notes are not translated.
- Layout supports longer translations without truncating critical actions.

## 26. Performance and Data Handling

Initial targets at representative production scale:

| Interaction | p95 target |
|---|---:|
| Authenticated shell interactive after valid session | < 2 seconds |
| Customer/global search response | < 150 ms API target plus rendering |
| Filter/sort feedback | < 100 ms visual response; result target < 1 second |
| Dashboard critical summary | < 1 second API target; usable page < 2 seconds |
| Detail page primary content | < 1 second after route |
| Dialog/open local interaction | < 200 ms |
| Bulk/import/export acknowledgement | < 1 second to job receipt |

- Use server pagination/filter/sort for operational data.
- Never load an entire tenant dataset into the browser.
- Cancel superseded queries and deduplicate identical in-flight requests.
- Cache only permission-safe scoped responses for bounded periods and invalidate
  on business/branch/session/permission change.
- Virtualize long display lists only when semantics, keyboard operation, and
  row measurement remain correct.
- Code split by route without delaying the authenticated shell.
- Keep widget refresh intervals bounded; visibility/focus may trigger a
  conditional refresh.

## 27. Analytics and Observability

Allowed product events include page viewed, filter applied, search completed,
workflow started/completed/failed, export requested, and job state changed.
Properties use opaque IDs, category, result, duration, count bucket, and scope
type—not names, phone numbers, notes, raw search, document names, or amounts
unless an approved aggregate definition exists.

Operational telemetry includes:

- frontend error rate and correlation ID;
- route/API latency;
- unauthorized/forbidden and concurrency outcomes;
- job polling duration/failure;
- accessibility regressions;
- browser/version and responsive class;
- stale/partial dashboard frequency.

Security events use the backend audit/security pipeline, not general analytics.

## 28. Testing and Acceptance Strategy

### 28.1 Functional

- Every role is tested in at least two businesses and two branches.
- All list filters, sorting, pagination, saved views, and deep links reproduce
  the same scope.
- Create/edit/disable/assignment/approval/export workflows cover success and
  every documented error.
- Currency, timezone, business-date, status, and report totals reconcile with
  source records.

### 28.2 Authorization and security

- Cross-business, cross-branch, nested-ID, filter, export, and property-level
  attempts deny safely.
- Hidden actions are also rejected when called directly.
- Role downgrade, disable, session revoke, and policy changes take effect
  within the security contract.
- Refresh reuse, CSRF, XSS, file upload, CSV formula, open redirect, and cache
  isolation tests pass.
- Break-glass access is time-bound, approved, bannered, and audited.

### 28.3 Accessibility and responsive

- Keyboard-only and screen-reader journeys cover dashboard, table, form,
  approval, report, and audit flows.
- Automated checks run per component/page, followed by manual assistive-
  technology verification.
- 600, 840, 1200, and 1600 dp widths, 200% zoom, high contrast, reduced motion,
  English, and Tamil are verified.

### 28.4 Reliability

- Individual widget and API failures remain isolated.
- Retry never duplicates a mutation, import, approval, notification, or export.
- `409`, `412`, `429`, expired session, permission change, and worker failure
  preserve explainable recovery.
- Browser refresh/back/forward retain safe URL state without replaying commands.

## 29. Definition of Ready for Frontend Implementation

An Admin Panel feature is ready only when:

- its API appears in the reviewed OpenAPI contract;
- permission codes and maximum role boundaries are approved;
- request/response/error/pagination/concurrency/idempotency behavior is defined;
- design states and responsive layouts are approved;
- audit events and sensitive-field classification are defined;
- product copy uses canonical domain terms;
- loading, empty, stale, partial, denied, and error states are specified;
- accessibility acceptance criteria exist;
- analytics contain no prohibited data;
- backend fixtures support every role and tenant/branch boundary.

## 30. Delivery Sequence

1. **Shell and contracted read paths:** authentication, tenant context,
   navigation, dashboard, customers, Collections, current reports, settings,
   personal notifications.
2. **Workforce and business administration:** only after users/roles/sessions/
   branches/rules contracts are approved.
3. **Operational commands:** assignments, approvals, plan versioning,
   reconciliation, documents/notes.
4. **Bulk and reporting:** imports, report extensions, expenses, Export Center.
5. **Communications and control plane:** templates/campaigns, audit explorer,
   platform operations.
6. **Future regulated/integration settings:** taxes, payment gateway, API keys
   only after separate scope/security/legal approval.

Each sequence is independently permission tested and deployable behind
server-controlled capability flags. A capability flag never replaces
authorization.

## 31. Open Decisions Requiring ADR or Contract Review

- React SPA versus Next.js rendering/deployment model.
- Browser refresh-token transport and CSRF architecture.
- Custom-role creation versus fixed canonical bundles.
- Dashboard layout persistence schema.
- Import file limits, retention, and duplicate-resolution policy.
- Adjustment/approval/reconciliation domain contracts.
- Expense model and cash-flow accounting definitions.
- Notification consent, provider, template approval, and retention.
- Platform control-plane isolation and break-glass implementation.
- Tax, payment gateway, backup operation, and API-key scope.

These are controlled decisions, not permission to invent local frontend
behavior. Until approved, the related navigation is unavailable rather than
nonfunctional.

## 32. Final Handoff Checklist

- [ ] Sitemap and route map match permission-filtered navigation.
- [ ] Branch Manager maps to canonical Manager.
- [ ] “Collection Plan” replaces lending terminology everywhere.
- [ ] Every dashboard figure has scope, definition, freshness, and drill-down.
- [ ] Every page has loading, empty, denied, stale, error, and success behavior.
- [ ] Every mutation has validation, concurrency, idempotency, audit, and
      recovery behavior.
- [ ] Permission matrix matches server-enforced permission codes and scope.
- [ ] Existing and missing API coverage are clearly separated.
- [ ] Tables, charts, dialogs, forms, and bulk actions pass accessibility review.
- [ ] Desktop, laptop, and tablet layouts meet responsive rules.
- [ ] Exports/imports are asynchronous, bounded, secure, and auditable.
- [ ] Super Admin control plane and break-glass access remain isolated.
- [ ] No direct database access, silent history rewrite, or sensitive browser
      persistence is introduced.
- [ ] Framework and security decisions produce ADRs before implementation.
