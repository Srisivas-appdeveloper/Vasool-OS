# Vasool OS Product Vision

- **Document status:** Approved
- **Version:** 1.0
- **Last updated:** 2026-07-23
- **Owner:** Product and Engineering
- **Next review:** 2026-10-23
- **Audience:** Founders, product managers, designers, engineers, QA, operations, security reviewers, and AI coding assistants

## 1. Executive Summary

Vasool OS is an offline-first collection management platform for independent financiers and businesses that collect recurring payments in the field. It replaces paper notebooks, fragmented spreadsheets, and memory-driven follow-ups with a fast, reliable daily operating system for customer records, due tracking, collections, receipts, history, reconciliation, and business insight.

The product is designed for environments where connectivity is intermittent, devices are affordable Android phones, users are moving between customers, and every additional tap creates friction. A collector must be able to identify the next customer, record a payment, confirm it, and move on in seconds without waiting for a network request.

Vasool OS is **not a lending, loan-origination, underwriting, credit-scoring, disbursement, or debt-recovery platform**. It records and manages recurring amounts that a business expects to collect. The platform must not imply that it evaluates borrowers, grants credit, determines interest, or enforces recovery.

The strategic objective is to become the trusted system of record for small recurring-collection businesses, beginning with a focused mobile workflow and expanding into team operations, reporting, and integrations without compromising offline reliability or ease of use.

## 2. Vision

> Make every recurring collection business faster, clearer, and more dependable than a paper notebook—even without internet access.

Vasool OS should give a business owner an accurate answer to three questions at any moment:

1. What should be collected today?
2. What has already been collected?
3. What remains pending, and why?

For field collectors, the product should feel like a purpose-built daily route book that is searchable, self-updating, and impossible to miscalculate. For owners, it should provide trustworthy operational visibility without requiring them to become accountants or software experts.

## 3. Product Principles

Every product, design, architecture, and implementation decision must reinforce these principles:

1. **Offline First:** Core work must remain available without the server. Network access improves freshness but never gates field collection.
2. **Fast in the Field:** The repeated collection path must minimize navigation, typing, waiting, and cognitive load on representative low-to-mid-range devices.
3. **Trust Through Accurate Records:** Confirmed local writes are durable, corrections are attributable, duplicates are prevented, and history is never silently rewritten.
4. **Simple Before Flexible:** Prefer a clear default workflow over configuration that makes routine work harder to understand or test.
5. **Explainable Data:** Every balance, status, total, and report must be traceable to understandable source records and explicit business rules.
6. **Secure by Default:** Tenant isolation, least privilege, protected local data, secure transport, and safe session behavior are baseline requirements.
7. **Owner Visibility Without Micromanagement:** Give owners the operational facts needed to run the business without invasive surveillance or unnecessary collector friction.
8. **Never Become Lending Software:** Vasool OS manages recurring collections; it must not originate, underwrite, disburse, price, or enforce loans.

When principles compete, correctness, tenant isolation, durable records, and user safety take precedence. The trade-off and its evidence must be documented.

## 4. Mission

Vasool OS exists to reduce the time, uncertainty, and revenue leakage involved in recurring collections. It will:

- make recording a routine collection faster than writing it in a notebook;
- preserve complete payment history without relying on memory or paper;
- continue operating during network loss and synchronize safely afterward;
- surface pending work at the right time instead of forcing manual review;
- give owners clear, explainable totals and trends;
- support multiple recurring-collection business models through configuration, not custom code;
- earn trust through transparent records, deliberate security, and recoverable operations.

## 5. The Problem

Recurring-collection businesses often operate through handwritten ledgers, messaging apps, loose receipts, and spreadsheets maintained after the working day. These tools are familiar but create structural problems:

- A collector spends time finding a customer page, calculating the expected amount, recording the payment, and updating totals.
- Missed or partial collections are easy to overlook.
- Owners cannot see current performance until notebooks are returned or data is re-entered.
- Paper records can be damaged, lost, duplicated, or altered without an audit trail.
- Historical questions require manually scanning pages.
- Multiple collectors may keep inconsistent records for the same customer.
- Network-dependent software becomes unusable in basements, rural areas, crowded markets, or low-signal neighborhoods.
- Generic accounting or CRM products impose terminology and workflows that are too broad for fast field collection.

The core product problem is therefore not merely digitization. It is creating a collection workflow that is measurably faster than paper while producing a more trustworthy operational record.

## 6. Target Market

### 6.1 Primary users

The initial product serves small and medium recurring-collection operations with one owner and up to dozens of collectors:

- independent financiers recording recurring collections;
- daily or weekly collection businesses;
- milk distributors;
- newspaper distributors;
- water-can suppliers;
- subscription-like local services;
- small businesses that repeatedly collect a known or expected amount from a customer.

### 6.2 User roles

#### Business owner or administrator

Creates the business workspace, configures collection rules, manages users, reviews performance, resolves discrepancies, exports records, and controls access.

#### Field collector

Views an assigned collection list, finds customers, records outcomes, reviews recent history, and works offline during a route.

#### Supervisor

Monitors one or more collectors, reassigns customers, reviews exceptions, and performs end-of-day reconciliation. This role may be combined with the owner role in smaller businesses.

#### Back-office operator

Maintains customer records, corrects authorized data errors, produces reports, and supports reconciliation. This is a later-stage role and does not justify a complex first-release workflow.

### 6.3 Buyer and user relationship

The business owner is normally the buyer and data controller. Field collectors are daily users. Product decisions must satisfy both:

- collectors need speed, clarity, and minimal data entry;
- owners need control, accuracy, accountability, and visibility.

Features that improve owner oversight at the cost of slowing every collection require strong evidence before adoption.

## 7. Jobs to Be Done

### 7.1 Field collector jobs

- “When I begin my route, show me whom I need to visit and what is expected.”
- “When a customer pays, let me record the result accurately in a few seconds.”
- “When a customer cannot pay in full, let me record the actual outcome without losing context.”
- “When there is no signal, let me continue working with confidence.”
- “When a customer questions a balance or previous payment, show me an understandable history.”
- “When I finish my route, tell me what I collected and what remains.”

### 7.2 Owner and supervisor jobs

- “When work is underway, show me current progress without calling each collector.”
- “When totals do not match, help me identify the source of the discrepancy.”
- “When a customer or collector disputes an entry, show me who recorded or changed it and when.”
- “When planning the next day, identify pending and overdue collections.”
- “When evaluating the business, provide totals and trends I can explain.”
- “When changing staff, preserve business records and control future access.”

## 8. Product Scope

### 8.1 Core capabilities

The product vision includes:

- business workspace and membership management;
- secure sign-in and device sessions;
- customer creation, search, status, contact details, notes, and assignment;
- configurable recurring payment schedules;
- a daily worklist ordered for fast action;
- full, partial, skipped, and no-collection outcomes;
- payment and collection history;
- pending and overdue views;
- local-first data access and durable synchronization;
- conflict detection and deterministic conflict handling;
- collector summaries and owner dashboards;
- end-of-day reconciliation support;
- filters, exports, and operational reports;
- audit history for sensitive actions;
- data backup, restore, retention, and account closure workflows;
- notifications and reminders where they provide clear value;
- an administrative web surface for authorized operational management.

### 8.2 Explicitly out of scope

The following are not part of Vasool OS unless separately approved through product, legal, security, and architecture review:

- loan applications or origination;
- borrower eligibility or credit scoring;
- underwriting or risk-based approval;
- lending offers or recommendations;
- fund disbursement;
- interest, penalty, or amortization calculations presented as lending services;
- automated debt-recovery actions;
- harassment-oriented calling or messaging workflows;
- access to unrelated contacts, messages, call history, or device data;
- public credit reporting;
- holding customer funds or operating as a payment wallet;
- tax filing or full double-entry accounting;
- employee surveillance or continuous background location tracking;
- irreversible deletion of financial records without a governed retention process.

External payment collection, messaging, maps, and accounting integrations may be considered later, but the system must remain useful without them.

## 9. Core Domain Language

Consistent language is required across product copy, APIs, database design, analytics, documentation, and support.

| Term | Meaning |
|---|---|
| Business | A tenant workspace representing one collection operation. |
| Member | An authorized user belonging to a business. |
| Customer | A person or business from whom the business expects recurring payments. |
| Collector | A business member authorized to perform field work and record collections. |
| Payment Schedule | The configured expectation for amount, frequency, start date, and optional end conditions. It is not a lending amortization schedule. |
| Occurrence | One dated expected payment event generated from a Payment Schedule. |
| Collection | The authoritative record that money was reported as received from a Customer against an Occurrence. It does not imply that Vasool OS processed or held the money. |
| Payment | The received amount and method represented within a Collection; it is not a separate lending transaction. |
| Pending | An expected collection that has not been fully satisfied or explicitly resolved. |
| Partial | A Collection lower than the expected amount, leaving a visible remainder according to business rules. |
| Skipped | A deliberate no-payment outcome with an optional reason; it is not the same as an unvisited customer. |
| Adjustment | An authorized, attributable correction that preserves the original record in audit history. |
| Assignment | Responsibility given to a Collector for a Customer or Occurrence. |
| Audit Log | An append-only security and accountability record of sensitive actions and changes. |
| Sync | Exchange of local changes and server changes while preserving causality and tenant isolation. |
| Reconciliation | Comparison of recorded collection totals with the collector’s declared or verified end-of-day total. |

The words *loan*, *borrower*, *EMI*, *lender*, and *recovery agent* must not be used as generic replacements for the terms above.

## 10. Experience Vision

### 10.1 Daily start

After opening the app, a collector sees today’s assigned work immediately from local data. The screen shows clear counts for remaining, completed, partial, and exception items. A network outage must not block access to the worklist.

### 10.2 Recording a collection

From the worklist, the collector opens a customer, sees the expected amount and relevant recent history, selects or enters the received amount, and confirms. The app updates the local record and totals immediately. Synchronization happens asynchronously and its state remains visible without interrupting the route.

For the common full-payment case, the interaction target is:

- no more than one navigation action from the worklist;
- a prefilled expected amount;
- one deliberate confirmation;
- immediate success feedback;
- return or advance to the next useful item.

### 10.3 Handling exceptions

Partial payment, skipped collection, customer unavailable, disputed amount, and correction are first-class outcomes. They must not be hidden in free-form notes. Each outcome should capture only the information needed for follow-up and audit.

### 10.4 End of day

The collector sees collected totals, item counts, pending items, unresolved sync issues, and reconciliation status. Owners and supervisors see the same underlying facts with permissions appropriate to their roles.

## 11. Performance Budgets

Performance goals are measured on supported low-to-mid-range Android devices with representative production-scale local data, not only on developer hardware.

| Experience | Product target |
|---|---:|
| Search locally cached customers | ≤ 150 ms at p95 after input settles |
| Open a cached Customer | ≤ 300 ms at p95 |
| Save a Collection durably and show success | ≤ 500 ms at p95 |
| Open the cached daily dashboard or worklist | ≤ 1 second at p95 |
| Cold app launch to a useful local screen | ≤ 2 seconds at p95 |
| Complete common full-payment workflow | ≤ 3 seconds for a practiced user |
| Any other core local mobile screen | ≤ 2 seconds at p95 |
| Background synchronization | No UI blocking or navigation delay |

Server synchronization is not part of the critical interaction time. A saved local action must never appear to fail merely because the server is temporarily unreachable. Budgets include local query, domain processing, state update, and visible rendering time. They exclude deliberate user input time.

Performance regressions that exceed a budget require a release-blocking defect or an approved ADR containing evidence, mitigation, an owner, and an expiry date. Automated benchmarks and representative-device profiling will enforce these budgets.

## 12. Quality Attributes

These non-functional requirements are release criteria, not aspirations. The system architecture, testing strategy, and deployment documentation must define how each attribute is measured and enforced.

### 12.1 Availability

- Core mobile workflows operate without the API, PostgreSQL, or internet connectivity.
- The mobile app reads and writes its authorized local working set while offline.
- Backend availability targets, maintenance policy, and degraded modes will be formalized in `13_DEPLOYMENT.md`; backend downtime must not invalidate already downloaded work.

### 12.2 Reliability and data integrity

- No Collection reported as successfully committed locally may disappear after app termination, device restart, retry, or synchronization.
- Synchronization is retryable and idempotent.
- Duplicate delivery must not create a duplicate Collection.
- Server acknowledgement must not overwrite a causally newer local change.
- Users can identify unresolved synchronization failures without inspecting logs.
- Backup restoration, migration rollback, and recovery procedures are tested.

### 12.3 Scalability

- A Business data model and synchronization partition must support at least 100,000 Customers and 1,000,000 Collection records without redesign.
- The hosted platform must scale to thousands of Businesses through tenant-aware indexing, bounded queries, background processing, connection management, and horizontal API scaling.
- Mobile clients must use bounded local working sets, indexed queries, pagination, and archival policies so platform-scale history is not loaded into memory or rendered at once.
- Scale claims must be verified with production-shaped load and data-volume tests before release.

### 12.4 Performance

- All core local mobile screens must meet the budgets in Section 11.
- Network latency and synchronization must not block field navigation or local Collection entry.
- Reporting queries must be bounded, indexed, observable, and protected from unbounded tenant-wide scans.

### 12.5 Maintainability

- Mobile and backend code must follow Clean Architecture, SOLID principles, feature-first modules, dependency injection, and repository boundaries.
- Business rules must not depend on Flutter widgets, HTTP handlers, database sessions, or infrastructure frameworks.
- Modules expose explicit contracts; global mutable state and hidden cross-feature dependencies are prohibited.
- Architecture boundaries are enforced through review, static analysis, and automated tests.

### 12.6 Testability

- Domain logic must remain deterministic and executable without a network, database server, device service, or UI runtime.
- Domain-layer automated test coverage must remain above 90% for both line and branch coverage.
- Coverage is a minimum guardrail, not a substitute for behavior, property, migration, synchronization, security, and failure-path tests.
- Every defect involving data loss, duplication, tenant leakage, or incorrect totals requires a regression test.

### 12.7 Security and privacy

- Every persisted and transmitted record is scoped to a Business tenant.
- Authorization is enforced server-side and reflected in offline data availability.
- Sensitive secrets use platform secure storage; sensitive business data must not appear in logs, analytics payloads, or crash reports.
- Security controls fail closed without making already authorized offline work unusable.

### 12.8 Observability

- Operational metrics distinguish local-write errors, sync backlog, rejected mutations, conflicts, API failures, database pressure, and infrastructure failures.
- Correlation identifiers trace a synchronization operation without logging sensitive payloads.
- Alerts must map to an owned runbook and an actionable service objective.

## 13. Offline-First Product Contract

The following contract guides all product and architecture decisions:

1. The device owns a durable local working set for the signed-in business and user.
2. Core reads use local data and do not wait for the network.
3. Core writes commit locally before the interface reports success.
4. Each mutation carries a stable identifier so retries are safe.
5. Sync status is observable at both record and application level where relevant.
6. Conflicts are resolved by explicit domain rules, not universal “last write wins.”
7. Security boundaries remain enforced offline; cached data is scoped to the authenticated business and device session.
8. Signing out, changing business, revoking a device, or removing a member follows a defined local-data policy.
9. The product does not promise that another device sees an offline action before synchronization.
10. Reports must state their freshness when unsynchronized changes could affect their totals.

## 14. Business Model Direction

The initial commercial model should be a business subscription rather than transaction-based pricing. Charging per collection would discourage complete recordkeeping and create unpredictable costs for high-frequency users.

A future tier structure may be based on operational value:

- single-owner or starter tier;
- team tier with multiple collectors and supervision;
- growth tier with advanced reporting, exports, integrations, and support.

Pricing, trials, taxes, app-store billing, and entitlements require validation and are not fixed by this document. Core data access and export must not be held hostage when a subscription changes state; the eventual policy must provide a fair read-only or export path.

## 15. Success Metrics

### 15.1 North-star outcome

**Successfully recorded collection outcomes per weekly active business**, paired with a reliability guardrail. Volume alone is insufficient: an event counts as successful only when it is durably saved and not left in an unresolved synchronization state beyond the defined threshold.

### 15.2 Release success thresholds

| Metric | Initial production target |
|---|---:|
| End-to-end collection workflows completed in under 30 seconds | ≥ 95% |
| Successful durable local writes | ≥ 99.9% |
| Eligible mutations synchronized successfully within 5 minutes of usable connectivity | ≥ 99% |
| Duplicate Collections created by the system | < 1 per 10,000 Collection attempts |
| Cold launches reaching a useful local screen within 2 seconds | ≥ 95% |
| Crash-free mobile sessions | ≥ 99.5% |
| Core local screens meeting their p95 performance budgets | 100% |
| Sensitive mutations represented in the Audit Log | 100% |

An *eligible mutation* is a valid, authorized queued change while the client has stable connectivity; authentication expiry, revoked access, invalid payloads, and deliberate server rejection are measured separately rather than hidden inside the sync-success rate. Measurements must define the app version, device class, observation window, minimum sample size, and telemetry exclusions.

### 15.3 Activation

- business workspace created;
- first collector or owner profile ready;
- first customers added or imported;
- first Payment Schedule configured;
- first five collection outcomes recorded;
- user returns on a second operating day.

### 15.4 Engagement and efficiency

- median and p95 time to record a full collection;
- percentage of expected collections given an explicit outcome;
- weekly active businesses and collectors;
- worklist completion rate;
- customer search success and time;
- proportion of core actions completed offline.

### 15.5 Trust and reliability

- local-write failure rate;
- synchronization success latency after connectivity returns;
- unresolved conflict rate;
- duplicate-entry incidence;
- crash-free sessions;
- support cases involving missing or incorrect records;
- backup restore test success;
- audit coverage for sensitive changes.

### 15.6 Business health

- activation-to-paid conversion;
- 30-day and 90-day retained businesses;
- collector seats per retained business;
- expansion and contraction by tier;
- support burden per active business;
- voluntary churn reasons.

Metrics must be segmented by business type, device class, connectivity quality, app version, and team size where privacy and sample size permit.

## 16. Product Guardrails

The following measures must not be optimized in isolation:

- More notifications must not come at the cost of customer harassment.
- Faster entry must not allow silent duplicates or unattributed changes.
- Owner visibility must not become unnecessary employee surveillance.
- Retention must not depend on data lock-in.
- Analytics detail must not expose sensitive customer data.
- Offline availability must not bypass authentication and local-data protection.
- Growth experiments must not obscure the product’s non-lending identity.

## 17. Security, Privacy, and Ethical Position

Collection history, contact details, amounts, staff activity, and business performance are sensitive. Vasool OS will apply least-privilege access, tenant isolation, encryption in transit, secure credential storage, auditable sensitive actions, controlled exports, and explicit retention rules.

The product will collect only information required for collection operations. Permissions such as contacts, camera, notifications, or location must be requested at the moment of use, explained in plain language, and avoided when an equivalent workflow exists without them. Continuous location tracking is not a default product capability.

Customer-facing communication must identify the business, use respectful language, honor applicable consent and opt-out rules, and avoid intimidation. Detailed controls, threat models, and incident response requirements belong in `06_SECURITY_ARCHITECTURE.md`.

## 18. Strategic Release Boundaries

### Phase 1: Trusted personal ledger

Prove that one owner or collector can manage customers, recurring expectations, daily outcomes, history, pending work, and basic reports faster than paper, entirely offline when necessary.

### Phase 2: Reliable team operations

Add multi-user assignment, role-based access, synchronization across devices, owner visibility, audit history, and reconciliation. Team features should follow evidence that the single-user domain model is stable.

### Phase 3: Business intelligence and scale

Add richer analytics, configurable reports, imports and exports, operational administration, and carefully selected integrations. Insights must remain traceable to underlying records.

### Phase 4: Ecosystem

Consider payment links, messaging providers, accounting exports, route assistance, and partner APIs where they improve collections without turning Vasool OS into a lender, wallet, or generic ERP.

Detailed sequencing, dependencies, and release criteria will be maintained in `ROADMAP.md`.

## 19. Future Considerations

The following capabilities are plausible extensions, not approved release commitments. Each requires customer validation, privacy and security review, offline behavior, operational ownership, measurable value, and an ADR when it changes system boundaries:

- **Payment gateway integration:** Create or reconcile payments through a regulated external provider without Vasool OS holding funds or becoming a wallet.
- **WhatsApp Business API:** Send consented receipts and reminders through approved templates with opt-out handling, rate limits, and a complete audit trail.
- **GST-ready exports:** Produce structured export data for reviewed tax workflows without positioning Vasool OS as tax-filing software.
- **Accounting integrations:** Export or synchronize approved summaries to accounting systems while preserving Vasool OS as the operational collection record.
- **Voice collection entry:** Support fast multilingual hands-free input with explicit confirmation before committing financial data.
- **OCR receipts:** Extract draft values from receipts while requiring human confirmation and retaining provenance.
- **Route optimization:** Suggest efficient visit ordering without continuous employee tracking or opaque decision-making.
- **Analytics AI:** Provide explainable forecasts, anomaly detection, and summaries that cite source records and never make lending or credit decisions.

“Future consideration” means *not now*. It does not override the explicit exclusions in Section 8.2. Roadmap inclusion requires separate approval.

## 20. Key Product and Architecture Trade-offs

### 20.1 Offline correctness versus implementation simplicity

A network-first CRUD architecture is simpler but fails the primary operating environment. Vasool OS accepts the additional complexity of local persistence, mutation queues, idempotency, conflict rules, and observability because offline reliability is a core differentiator.

### 20.2 Fast defaults versus flexible workflows

The product will optimize the common full-collection path while exposing explicit exception actions. It will not force every possible outcome through one highly configurable form.

### 20.3 Immutable history versus easy editing

Directly overwriting collection history is simple but undermines trust. Sensitive corrections should be modeled as attributable adjustments or controlled revisions so users can understand what changed.

### 20.4 Broad market versus coherent domain

The target industries differ in what they deliver, but their collection workflow is similar. Vasool OS will model customers, expectations, occurrences, outcomes, and assignments rather than embed industry-specific inventory or delivery management into the core.

### 20.5 Real-time appearance versus honest freshness

Offline-first systems cannot guarantee immediate cross-device visibility. The product will communicate synchronization and report freshness honestly rather than displaying false precision.

## 21. Principal Risks and Mitigations

| Risk | Impact | Product-level mitigation |
|---|---|---|
| Users perceive data as lost during sync | Loss of trust and churn | Durable local commits, visible sync state, retry, auditability, and tested recovery |
| Duplicate collection entries | Incorrect balances and disputes | Idempotent mutations, duplicate warnings, and controlled correction workflow |
| Product drifts into lending functionality | Legal, ethical, and positioning risk | Explicit non-goals, terminology rules, and formal review for scope changes |
| Too many configuration options slow field work | Reduced adoption | Opinionated defaults and separation of setup from daily workflow |
| Shared devices expose customer data | Privacy and security incident | Secure sessions, local encryption strategy, inactivity controls, and remote revocation policy |
| Low digital literacy creates setup failure | Poor activation | Guided onboarding, plain language, sensible defaults, and import assistance |
| Reports disagree with field records | Loss of owner confidence | Single domain definitions, freshness indicators, reconciliation, and traceable calculations |
| Cheap devices or large local datasets degrade performance | Product becomes slower than paper | Explicit performance budgets, indexed local queries, pagination, profiling, and scale tests |
| Staff misuse exports or customer data | Privacy harm | Least privilege, export controls, audit logging, and owner-facing access management |

## 22. Assumptions Requiring Validation

These assumptions allow design work to proceed but must be tested through customer interviews, prototypes, and pilot telemetry:

- Android is the primary field platform; iOS support is not required for the first release.
- Most businesses have fewer than 10 active collectors initially, while the architecture should support larger teams.
- A Customer normally belongs to one Business and may have one or more active Payment Schedules.
- The full expected amount is the most common daily outcome.
- Collectors can identify customers through name, phone, local reference, or route grouping without continuous GPS.
- Owners are willing to perform initial setup if daily usage becomes materially faster.
- Businesses need understandable operational totals more urgently than formal accounting statements.
- The server can remain eventually consistent with field devices as long as local status and report freshness are clear.
- Sensitive financial records require deliberate retention and correction rules even where local regulation is not explicit.

Invalidated assumptions must result in an architecture decision record or a revision to this document before implementation behavior changes.

## 23. Product Decision Framework

Every proposed feature should answer:

1. Which target user and job does it serve?
2. Does it make the daily collection loop faster or more trustworthy?
3. What happens when the device is offline?
4. What new sensitive data or permission does it introduce?
5. How does it affect synchronization and conflict behavior?
6. Can the user understand and reverse its outcome?
7. Is it collection management, or does it move the product toward lending or unrelated ERP scope?
8. What measurable result would justify keeping it?

A feature should not enter implementation without an owner, acceptance criteria, offline behavior, permission model, analytics definition, error states, and a test strategy.

## 24. Architecture Decision Records

Major architectural decisions require an Architecture Decision Record (ADR) approved before implementation. ADRs are immutable decision snapshots: a later decision supersedes an earlier ADR instead of rewriting its history.

An ADR must state:

- context and the concrete problem;
- decision drivers and constraints;
- considered options;
- selected decision and rationale;
- offline, synchronization, tenant-isolation, security, performance, and migration consequences;
- rejected alternatives and trade-offs;
- validation evidence;
- owner, approvers, status, and date;
- rollback or supersession conditions.

Decisions that require an ADR include, but are not limited to:

- local persistence technology, such as SQLite/Drift versus Isar or Hive;
- synchronization protocol, mutation queue, retry, and tombstone strategy;
- conflict detection and resolution rules;
- event sourcing versus state-based persistence;
- UUID format and identifier ownership;
- tenancy model and authorization boundaries;
- changes to protected domain entities;
- breaking API or synchronization-contract changes;
- adoption of a new runtime, framework, state-management approach, or production dependency;
- changes to audit, encryption, retention, backup, or recovery architecture.

ADRs will live under `docs/adr/` using the format `ADR-NNN-short-title.md`. `03_SYSTEM_ARCHITECTURE.md` will define the initial ADR index and approval workflow.

## 25. Protected Domain Model

The following conceptual entities form the frozen core domain:

| Entity | Protected responsibility |
|---|---|
| Business | Tenant and ownership boundary for all operational data. |
| Customer | Party from whom recurring payment is expected. |
| Collector | Authorized business member performing and recording field collections. |
| Payment Schedule | Rule describing recurring expected payments. |
| Occurrence | One dated expected payment event derived from a Payment Schedule. |
| Collection | Durable record of money reported as received against an Occurrence. |
| Assignment | Responsibility mapping between a Collector and Customer or Occurrence. |
| Adjustment | Authorized correction that preserves historical accountability. |
| Audit Log | Append-only evidence of sensitive actions and changes. |

These responsibilities and names are frozen before implementation. Database tables, aggregates, value objects, and storage representations will be refined in `04_DATABASE_DESIGN.md`, but they must preserve this language and meaning.

Adding, removing, renaming, merging, splitting, or materially changing a protected entity requires:

1. approval from Product and Engineering owners;
2. an accepted ADR;
3. updates to the PRD, database design, API specification, analytics definitions, and AI rules;
4. a compatibility and data-migration plan;
5. synchronization, offline, tenancy, audit, and rollback impact analysis.

Implementation convenience alone is not sufficient reason to change the domain model.

## 26. AI Coding Guardrails

AI assistants are implementation collaborators, not architecture authorities. They must follow the approved documentation hierarchy and stop when a requested change conflicts with it.

AI assistants must never:

- rename, redefine, or duplicate canonical domain concepts;
- introduce an alternative architecture, state-management pattern, persistence model, or sync mechanism without an approved ADR;
- bypass offline-first rules by making a core workflow depend on a network response;
- skip, weaken, or emulate tenant isolation only in the UI;
- place business logic inside Flutter widgets, FastAPI route handlers, or infrastructure adapters;
- introduce global mutable state;
- add or upgrade a package without explicit approval and compatibility review;
- modify API, event, database, or synchronization contracts without an approved ADR and migration plan;
- silently overwrite history, suppress conflicts, or use universal last-write-wins behavior;
- lower performance, test coverage, security, privacy, audit, or accessibility requirements to make a task pass;
- generate placeholder production logic, fake security controls, or unverified claims of completion.

When requirements are ambiguous, an AI assistant must consult the canonical documents, identify the conflict, and request a decision only when a safe, compliant interpretation cannot be made. Detailed enforcement instructions will be defined in `11_AI_RULES.md`, `AGENTS.md`, `CLAUDE.md`, and `CODEX.md`.

## 27. Definition of Product-Vision Compliance

An implementation direction complies with this vision only if:

- the core collection workflow remains locally available;
- common actions meet the stated interaction budgets under representative conditions;
- records are tenant-scoped, attributable, and recoverable;
- the system uses the canonical domain language;
- the design does not introduce lending decisions or lending product behavior;
- field speed and owner trust are both considered;
- exceptions and synchronization states are visible;
- success can be evaluated through defined measures;
- material deviations are documented and approved before release.

## 28. Document Relationships

This document defines the enduring product intent and boundaries. Subsequent documents must refine, not contradict, it:

- `02_PRD.md` converts the vision into personas, functional requirements, user journeys, acceptance criteria, and release scope.
- `03_SYSTEM_ARCHITECTURE.md` defines components, boundaries, data flow, synchronization, and quality attributes.
- `04_DATABASE_DESIGN.md` formalizes the canonical domain model, constraints, tenancy, history, and indexes.
- `05_API_SPECIFICATION.md` defines contracts without making the mobile client network-dependent.
- `06_SECURITY_ARCHITECTURE.md` defines threat models, controls, privacy, retention, and incident response.
- `07_UI_UX_GUIDELINES.md` translates speed, clarity, accessibility, and trust into interaction rules.
- `08_FLUTTER_ARCHITECTURE.md` defines the mobile implementation boundaries and local-first behavior.
- `09_BACKEND_ARCHITECTURE.md` defines service, persistence, authorization, and background-work patterns.
- `10_DESIGN_SYSTEM.md` defines reusable visual and interaction tokens and components.
- `11_AI_RULES.md`, `CLAUDE.md`, `CODEX.md`, and `AGENTS.md` constrain AI-assisted implementation to the approved architecture.
- `12_TESTING_STRATEGY.md` verifies functional behavior and quality attributes.
- `13_DEPLOYMENT.md` defines environments, delivery, observability, backup, and recovery.
- `ROADMAP.md` sequences delivery against validated outcomes and dependencies.

When a later document reveals a conflict, the conflict must be resolved explicitly. It must not be hidden through inconsistent terminology or implementation-specific exceptions.

## 29. Document Control

| Field | Value |
|---|---|
| Document | Vasool OS Product Vision |
| Version | 1.0 |
| Status | Approved |
| Last updated | 2026-07-23 |
| Owner | Product and Engineering |
| Next review | 2026-10-23 |

This document must be reviewed at least quarterly and whenever product positioning, protected domain concepts, offline guarantees, quality targets, or regulatory assumptions materially change. Approved revisions must update the version, date, decision history, and affected downstream documents.
