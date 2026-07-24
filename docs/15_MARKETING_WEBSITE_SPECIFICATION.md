# Vasool OS Marketing Website Specification

## Document Control

| Field | Value |
|---|---|
| Version | 1.0 |
| Status | Approved functional and content specification |
| Owner | Vasool OS Product, Design, and Growth |
| Last updated | 2026-07-24 |
| Next review | 2026-10-24 |
| Initial market | India |
| Expansion posture | Locale-, currency-, region-, and consent-ready |
| Canonical dependencies | Product Vision, Security Architecture, Design System, Admin Panel Specification |

This document defines the public website’s experience, content hierarchy,
conversion model, SEO, performance, accessibility, analytics, and governance.
It does not include implementation code, approve unverified marketing claims,
or set commercial prices.

## 1. Website Mission

The website must help a visitor understand Vasool OS in one minute and decide
whether to request a demonstration with confidence.

It should:

- explain the collection-management problem in plain language;
- demonstrate why offline-first field operation matters;
- show how mobile field work and owner visibility fit together;
- build trust through precise, verifiable product and security statements;
- qualify and generate demo requests;
- support future self-service trial/onboarding without prematurely promising
  it;
- attract appropriate organic demand in India;
- expand to other regions without restructuring routes, components, analytics,
  or content governance.

The primary conversion is a completed, consented **Request Demo** submission.
The secondary conversions are viewing Pricing, exploring a relevant Solution,
contacting Sales, and using the Login redirect.

## 2. Protected Product Positioning

### 2.1 Canonical category

**Vasool OS is an offline-first recurring collection management platform.**

It helps businesses organize Customers, expected collection events, received
Collections, pending work, field assignments, history, reports, and operational
oversight.

### 2.2 What the website must not claim

Vasool OS is not:

- a loan application, origination, underwriting, or disbursement platform;
- a credit-scoring or borrower-eligibility service;
- an interest, penalty, EMI, or amortization engine;
- a debt-recovery enforcement or harassment tool;
- a wallet, bank, payment processor, or custodian of customer money;
- a complete accounting, tax-filing, or regulatory-compliance product;
- certified, audited, “bank grade”, “military grade”, or compliant with a named
  law/standard unless current evidence and legal approval exist.

The website may describe use by organizations that finance or recover money
only for the narrow purpose of organizing recurring collection operations.
It must not imply that Vasool OS originates, prices, approves, services, or
enforces loans.

### 2.3 Approved one-sentence explanations

**Primary:**

Vasool OS helps recurring collection businesses manage customers, daily work,
received amounts, pending collections, and reports—even when the internet is
unreliable.

**Short:**

Offline-first software for faster, clearer recurring collections.

**Owner value:**

Give field teams a faster daily workflow and owners an explainable view of what
was expected, collected, and left pending.

**Non-lending clarification:**

Vasool OS records collection operations; it does not originate, underwrite,
disburse, or enforce loans.

### 2.4 Brand promise

**Every collection clear. Every record trusted.**

This line may become the public brand promise after trademark, translation, and
customer-comprehension review. Until approved for campaign use, it can appear
as supporting copy rather than an absolute guarantee.

## 3. Audience and Buying Context

### 3.1 Primary audience

| Segment | Current problem | Decision criteria | Relevant proof |
|---|---|---|---|
| Individual financiers | Notebook search, missed follow-up, uncertain totals | Simple setup, speed, offline use | Mobile workflow and clear history |
| Small finance companies | Multiple collectors and fragmented records | Roles, branches, audit, reporting | Admin dashboard and controlled access |
| Daily collection businesses | High-frequency repetitive collection entry | Few taps, pending visibility, reliability | Daily worklist and offline save |
| Chit fund operators | Recurring member collection recordkeeping | Schedules, receipts, history, reports | Configurable collection expectations |
| Microfinance organizations | Distributed field collection operations | Offline availability, permissions, scale | Assignment, multi-branch, audit |
| Collection agencies | Team assignments and client-authorized collection records | Accountability, evidence, reporting | Audit trail and scoped access |
| Loan collection teams | Recording assigned collection outcomes | Fast field workflow and supervision | Non-lending operational recordkeeping only |

The initial ideal customer has one owner, one or more field Collectors, recurring
expected amounts, intermittent connectivity, and dissatisfaction with notebooks
or spreadsheets.

### 3.2 Decision makers and influencers

- Buyer: Business Owner or senior operator.
- Champion: Branch Manager, supervisor, or operations lead.
- Daily user: Field Collector.
- Reviewer: Accountant, IT/security contact, or external advisor.

The website addresses owner outcomes without promising employee surveillance.
Collector-facing content emphasizes speed and reliable offline work.

### 3.3 Visitor awareness levels

| Stage | Visitor question | Website response |
|---|---|---|
| Problem aware | “How do I stop losing track of daily collections?” | Home benefits and industry solution |
| Solution aware | “Will collection software work without internet?” | Offline feature proof and FAQ |
| Product aware | “Can this support my team and branches?” | Features, admin preview, role matrix |
| Evaluation | “Is it secure, affordable, and suitable?” | Security, Pricing, FAQ, demo |
| Existing customer | “Where do I sign in?” | Stable Login redirect |

## 4. Conversion and Success Model

### 4.1 Primary funnel

```text
Qualified landing
→ Understand category/value
→ See relevant workflow or solution
→ Review trust/pricing
→ Start Request Demo
→ Submit with consent
→ Confirmation and sales follow-up
```

### 4.2 Conversion goals

| Goal | Event | Quality condition |
|---|---|---|
| Demo request | `demo_submit_success` | Server accepted; spam/duplicate policy passed |
| Demo start | `demo_form_start` | First intentional field interaction |
| Contact sales | `contact_sales_click` | From Pricing or Enterprise |
| Qualified solution engagement | `solution_engaged` | Relevant solution plus feature/pricing view |
| Login | `login_redirect_click` | Redirect initiated; no auth data collected by marketing analytics |

### 4.3 Initial success measures

- qualified demo completion rate by channel and landing page;
- form completion and field-level abandonment without capturing field values;
- organic impressions/clicks for approved non-lending queries;
- Pricing-to-demo conversion;
- solution-page-to-demo conversion;
- valid lead rate and sales acceptance rate;
- Core Web Vitals pass rate at the 75th percentile;
- accessibility defect escape rate;
- consent rate reported separately from total traffic.

No target percentage is published until enough privacy-safe baseline volume
exists. Internal targets require a measurement plan, owner, and review date.

## 5. Sitemap and URL Structure

### 5.1 Public sitemap

```text
/
├── /features
│   ├── /features/customer-management
│   ├── /features/daily-collections
│   ├── /features/offline-mode
│   ├── /features/reports-analytics
│   ├── /features/notifications
│   ├── /features/multi-branch
│   ├── /features/role-management
│   ├── /features/mobile-app
│   ├── /features/admin-dashboard
│   └── /features/audit-logs
├── /solutions
│   ├── /solutions/individual-financiers
│   ├── /solutions/finance-companies
│   ├── /solutions/chit-fund-collection-operations
│   ├── /solutions/field-collection-teams
│   └── /solutions/collection-agencies
├── /pricing
├── /security
├── /about
├── /contact
├── /blog
│   ├── /blog/{category}
│   └── /blog/{article-slug}
├── /faq
├── /request-demo
├── /privacy
├── /terms
├── /cookie-policy
└── /login
```

The phrase “loan recovery” may appear in contextual body copy when addressing a
visitor’s current organization type, but the canonical solution URL is
`/solutions/field-collection-teams`. This prevents the product category and
search footprint from drifting into debt-enforcement software.

### 5.2 Utility and machine routes

```text
/sitemap.xml
/robots.txt
/manifest.webmanifest
/opengraph-image
/favicon.ico
/404
/500
/request-demo/thank-you
/unsubscribe
/consent/preferences
```

Preview, staging, internal search, form-processing, and authenticated application
routes are excluded from indexing.

### 5.3 International URL strategy

Initial English India pages use unprefixed URLs. When the second public locale
ships, migrate through an approved SEO plan to locale-prefixed routes:

```text
/en-in/...
/ta-in/...
/en-gb/...
```

The migration requires permanent redirects, self-referencing canonicals,
reciprocal `hreflang`, an `x-default`, localized sitemaps, and Search Console
verification. Machine translation is never auto-indexed without human review.

## 6. Global Navigation and Visitor Flow

### 6.1 Desktop header

- Logo links to Home.
- Primary links: Features, Solutions, Pricing, Security, Resources.
- Resources menu: Blog, FAQ, About, Contact.
- Secondary action: Log in.
- Primary action: Request Demo.
- Sticky behavior begins after the hero leaves view; height remains 72 dp.

The active section is visible. Dropdowns open by pointer or keyboard, close with
Escape, and do not contain hidden hover-only paths.

### 6.2 Mobile header

- 64 dp header with logo, Request Demo, and menu button.
- Full-height menu uses accordions for Features, Solutions, and Resources.
- Focus is trapped while open and restored to the menu button on close.
- Request Demo remains visible but never covers consent or form controls.

### 6.3 Footer

Columns:

- Product: Features, Offline Mode, Admin Dashboard, Security, Pricing.
- Solutions: approved solution pages.
- Resources: Blog, FAQ, Contact.
- Company: About, Request Demo, Login.
- Legal: Privacy, Terms, Cookie Policy, Consent Preferences.
- Locale/region selector when more than one locale is available.

Footer also includes legal entity/contact details after verification, copyright,
social links only for maintained accounts, and a concise non-lending
clarification.

### 6.4 Navigation priorities

1. Explain the product.
2. Match the visitor to a workflow/solution.
3. Establish trust and commercial fit.
4. Convert to a demo.
5. Redirect existing users to the application.

No page traps visitors in a form. Logo, navigation, footer, privacy, and consent
preferences remain available.

### 6.5 Navigation flows

```text
Problem-aware visitor
Home → Relevant benefit → Feature/Solution → Trust or Pricing → Request Demo

Evaluation visitor
Feature/Solution → Security → Pricing/FAQ → Request Demo

Content visitor
Search → Blog article → Related capability → Solution/Pricing → Request Demo

Enterprise/security visitor
Solution → Security → Contact Sales → Request Demo qualification

Existing customer
Any page → Log in → allowlisted application sign-in

Privacy/legal visitor
Any page → Privacy/Terms/Cookies → Consent Preferences or Contact
```

Back/forward navigation preserves the visitor’s page and consent-safe campaign
context. It never resubmits a form or repeats a conversion event.

## 7. Shared Page Template

Every indexable page includes:

1. unique title and description;
2. one clear H1;
3. benefit-led introduction;
4. proof or workflow evidence;
5. relevant objections/FAQ;
6. contextual CTA;
7. breadcrumb on pages below top level;
8. related content;
9. footer and legal navigation.

Claims, prices, testimonials, logos, screenshots, statistics, and compliance
language pass content governance before publication.

## 8. Home Page Specification

### 8.1 Page objective

Explain the category, establish relevance and trust, demonstrate differentiated
workflows, and move qualified visitors to Request Demo.

### 8.2 Hero banner

**Recommended H1:**

Run recurring collections faster—even without internet.

**Supporting copy:**

Manage customers, today’s work, received amounts, pending collections, and
reports from one mobile-first system built for field teams and business owners.

**Primary CTA:** Request a demo

**Secondary CTA:** See how it works

Hero trust line:

- Built for intermittent connectivity.
- Clear collection history.
- Mobile field app and owner dashboard.

Visual: a real product-composite showing today’s mobile worklist beside an
owner dashboard. Data must be obviously fictional and privacy-safe, with
credible Indian names/currency only after content review. Do not use stock
imagery of distressed customers, cash intimidation, handcuffs, or aggressive
recovery.

### 8.3 Product overview

Three-step explanation:

1. **Plan the day:** See assigned Customers and expected collection events.
2. **Record the outcome:** Save full, partial, missed, or pending outcomes
   clearly—even offline.
3. **Understand the business:** Review synchronized totals, history, reports,
   and exceptions.

Each step links to a relevant feature page and includes a concise alt text or
caption.

### 8.4 Key benefits

| Benefit | Visitor-facing message | Supporting evidence |
|---|---|---|
| Faster field work | Spend less time searching and writing | Search, prefilled expectation, short confirmation path |
| Works through weak connectivity | Keep recording when the signal drops | Durable local save and later synchronization |
| Fewer forgotten follow-ups | Pending and partial outcomes stay visible | Structured states and worklists |
| Records people can explain | Understand who recorded what and when | History, Adjustment, and audit design |
| Owner visibility | See operational progress without calling every Collector | Dashboard with freshness and scope |
| Team control | Give each role only the access it needs | Roles, branches, sessions, and audit |

Avoid quantified savings until measured through an approved customer study.

### 8.5 Feature highlights

Six initial cards:

- Customer Management
- Daily Collections
- Offline Mode
- Reports & Analytics
- Multi-Branch & Roles
- Audit & History

Each card contains outcome, one-sentence behavior, icon, and deep link. The
section ends with “Explore all features”.

### 8.6 Dashboard preview

Show:

- today expected/received/pending;
- active Customers/Collectors;
- trend chart;
- recent activity;
- explicit “Updated” timestamp.

The preview caption says that available widgets and permissions depend on plan
and role. It must not show invented revenue, profit, interest, or credit risk.
A static responsive image is the performance default; an interactive demo is a
future experiment with a strict JavaScript budget.

### 8.7 Mobile app preview

Storyboard:

1. today’s assigned list;
2. open Customer;
3. confirm received amount;
4. “Saved offline” then “Synced” as distinct states;
5. view pending/history.

Use three static frames on desktop and a swipeable, button-controlled sequence
on mobile. The experience works without auto-rotating carousels.

### 8.8 Testimonials

Testimonials are published only after written permission and verification.
Required fields:

- attributable person, role, and organization;
- approved quote;
- source/interview date;
- permission scope and expiry/review;
- result methodology for any number;
- optional approved portrait/logo.

Until verified testimonials exist, omit this section entirely. Do not publish
fabricated quotes, anonymous “customer” claims, or empty testimonial cards.

### 8.9 Industries served

Cards:

- Individual financiers
- Finance companies
- Daily collection businesses
- Chit fund collection operations
- Field collection teams
- Collection agencies
- Recurring delivery/subscription businesses

Every card describes recurring collection recordkeeping, not lending or
recovery enforcement.

### 8.10 Security and trust

Approved themes:

- tenant-separated business workspaces;
- role-based access;
- secure transport;
- protected sessions and device review;
- auditable sensitive actions;
- encrypted-storage architecture;
- controlled exports;
- backup and incident-response planning.

Use “designed to”, “architecture includes”, or “security baseline requires”
until the control is implemented and independently verified. Link to Security.
Do not use certification badges without current evidence.

### 8.11 Pricing preview

Show Starter, Professional, and Enterprise with ideal-customer description and
top differentiators. Public monetary prices remain unpublished until the
commercial model is approved. CTA:

- Starter/Professional: Request plan details.
- Enterprise: Contact Sales.

The section says pricing is business-subscription based, not charged per
Collection, only after commercial approval confirms that policy.

### 8.12 Home FAQ

Six concise questions:

1. What is Vasool OS?
2. Does it work without internet?
3. Is Vasool OS a loan app?
4. Can multiple Collectors and branches use it?
5. What happens to existing notebook or spreadsheet data?
6. How do I see a demo?

Answers link to detailed pages. FAQ content is visible HTML, not hidden solely
for search markup.

### 8.13 Final CTA

**Heading:** See how Vasool OS fits your collection workflow.

**Copy:** Tell us how your team works today. We’ll focus the demo on your
customers, field process, branches, and reporting needs.

**Primary:** Request a demo

**Secondary:** Contact us

### 8.14 Home content order by viewport

Mobile preserves the same semantic order as desktop. Visual reordering through
CSS must not create a different keyboard/reading order.

## 9. Features Hub and Detail Pages

### 9.1 Features hub

The hub groups features by job:

- **Prepare:** Customers, Collection Plans, assignments.
- **Collect:** Today’s work, search, full/partial/missed outcomes, offline mode.
- **Understand:** Pending, history, dashboard, reports.
- **Operate:** Branches, roles, notifications, admin dashboard.
- **Trust:** Audit logs, sessions, controlled corrections, backups.

Each feature card includes outcome, who benefits, availability status, related
solution, and demo CTA.

### 9.2 Feature detail template

1. outcome-led H1;
2. problem and current workaround;
3. workflow in 3–5 steps;
4. product screenshot/caption;
5. role-specific benefits;
6. offline/security/permission behavior;
7. related features;
8. FAQ;
9. Request Demo CTA.

### 9.3 Feature content requirements

| Feature | Core story | Required caveat/proof |
|---|---|---|
| Customer Management | Searchable profiles, contacts, schedules, notes, assignment, history | Data access follows role/branch scope |
| Daily Collections | Today list and structured received/partial/missed outcomes | A Collection records reported receipt; Vasool OS does not hold funds |
| Offline Mode | Core field work continues without server availability | “Saved offline” differs from “Synced”; exact offline availability depends on session policy |
| Reports & Analytics | Explainable daily/weekly/monthly totals and drill-down | Figures show scope, timezone, freshness, definitions |
| Notifications | Operational updates, reminders, report/security notices | Consent, quiet hours, templates, and sensitive-content rules |
| Multi-Branch Support | Branch-scoped staff, Customers, reports, and oversight | Access remains tenant/branch authorized |
| Role Management | Owner, Manager, Collector, Accountant, Viewer boundaries | Server enforces permissions; roles do not bypass data scope |
| Mobile App | Fast, mobile-first field experience | Supported platforms/release availability must be current |
| Admin Dashboard | Owner/Manager overview, workforce, reports, configuration | Web admin requires network; it is not the offline field app |
| Audit Logs | Sensitive action and change evidence | Not every operational view exposes every restricted audit field |

No feature is labeled “available” before it meets release acceptance. Use
`Available`, `Pilot`, `Planned`, or omit from public navigation; the status must
come from a maintained release registry.

## 10. Solutions Pages

### 10.1 Solutions hub

Lead with business problems, not legal or industry endorsements:

- repeated daily/weekly collection schedules;
- notebooks and spreadsheets;
- distributed field teams;
- weak connectivity;
- delayed owner visibility;
- disputed or missing history.

The hub routes visitors to the closest operating model and states that final fit
depends on configuration, policy, and applicable law.

### 10.2 Individual Financiers

**H1:** Replace the daily collection notebook with a clearer system.

Focus:

- quick setup and Customer search;
- today/pending work;
- offline operation;
- understandable history;
- simple reports and backups.

Do not describe loan origination, borrower assessment, interest, or recovery
tactics.

### 10.3 Finance Companies

**H1:** Give field teams speed and owners operational visibility.

Focus:

- multiple Collectors and branches;
- assignments and role boundaries;
- daily progress and reconciliation;
- controlled corrections;
- reporting, exports, and audit.

Qualification CTA asks about branches, Collectors, Customers, and current
process—not loan book value.

### 10.4 Chit Fund Collection Operations

**H1:** Organize recurring member collections and history.

Focus:

- recurring expected amounts;
- member/Customer records;
- received, partial, missed, and pending outcomes;
- receipts/history;
- Collector and branch oversight.

The page does not imply legal suitability, registration support, auction
management, dividend calculation, or regulatory compliance. Legal/commercial
review is required before paid campaigns target regulated chit-fund operators.

### 10.5 Loan Recovery Teams / Field Collection Teams

Public navigation label: **Field Collection Teams**.

**H1:** Record assigned collection outcomes with speed and accountability.

The page can state: “If your organization manages loan collection operations,
Vasool OS may support the field recordkeeping layer only.”

Focus:

- assigned worklists;
- accurate outcome recording;
- offline field availability;
- supervisor visibility;
- audit and controlled access.

Explicit exclusions:

- no borrower scoring;
- no automated recovery strategy;
- no intimidation or harassment workflows;
- no continuous employee/customer tracking;
- no legal-enforcement automation;
- no loan servicing calculations.

### 10.6 Collection Agencies

**H1:** Keep collection teams, assignments, outcomes, and reports organized.

Focus:

- tenant/branch/team scope;
- Customer assignment;
- standardized outcomes;
- auditable changes;
- client-ready operational reporting where contractually permitted.

The product must not enable unauthorized data sharing between agency clients.
Multi-client isolation requires an approved tenant model.

### 10.7 Microfinance organizations

Microfinance is addressed within Finance Companies or Field Collection Teams
until dedicated regulatory and product-fit review is complete. If a dedicated
page is approved later, it retains the same non-origination, non-underwriting,
and non-servicing boundaries.

## 11. Pricing Page

### 11.1 Pricing principle

Pricing is transparent about packaging and billing basis without publishing
invented amounts. Commercial amounts, limits, taxes, currency, trial terms,
refunds, and entitlement behavior require approval before display.

### 11.2 Package intent

| Plan | Best for | Core package intent | CTA |
|---|---|---|---|
| Starter | Individual/small collection operations | Core Customers, daily work, offline mobile, basic reports | Request plan details |
| Professional | Growing multi-user businesses | Team roles, branches, admin dashboard, richer reports, audit | Request a demo |
| Enterprise | Larger or complex organizations | Advanced governance, support, integrations, scale review | Contact Sales |

### 11.3 Feature comparison

The published comparison uses only approved entitlements. Required rows:

- active users/Collectors;
- Customers;
- branches;
- mobile app;
- offline field workflow;
- Customer management;
- today/pending/history;
- reports;
- exports;
- admin dashboard;
- roles/permissions;
- audit logs;
- notifications;
- import;
- support/service level;
- onboarding/training;
- integrations/API access;
- security/governance options.

Use exact limits or “Included / Optional / Not included”; never use ambiguous
checkmarks for materially different limits. A plan comparison is keyboard-
navigable and reflows to plan cards on mobile.

### 11.4 Commercial disclosures

When prices launch, show:

- billing period and currency;
- whether taxes are included;
- per-business/user/branch basis;
- included limits and overage behavior;
- cancellation/downgrade/data-export path;
- offer/trial eligibility and expiry;
- support level;
- effective date and regional availability.

Charging per Collection is discouraged because it can discourage complete
recordkeeping; any such model requires product approval.

### 11.5 Free trial

Free Trial is future scope. Until self-service provisioning, consent, abuse
prevention, support, entitlement, and deletion/export flows are approved, the
site uses “Request a demo” and does not present a disabled or deceptive
“Start free” button.

### 11.6 Pricing FAQ

- Is pricing per user, branch, or business?
- Can I change plans?
- Is onboarding included?
- Can I import existing Customer records?
- What happens to my data if I cancel?
- Is a free trial available?
- Are taxes included?
- Do you offer Enterprise support?

Answers use the approved commercial policy; unavailable decisions say that the
sales team will confirm them, not “coming soon”.

## 12. About Page

Purpose: establish mission, judgment, and accountability without fictional
company history.

Sections:

- Mission: make recurring collection work faster and records more dependable.
- Why this problem matters: notebook/spreadsheet limitations and weak
  connectivity.
- Product principles: offline first, fast in field, explainable, secure,
  non-lending.
- Who the product is for.
- Responsible design: respectful communication, minimal data, no coercive
  recovery/surveillance.
- Leadership/team only after names, roles, bios, and photos are approved.
- Company/legal details and careers only when operational.
- CTA: Talk to our team.

Do not invent founding dates, locations, investors, customer counts, awards, or
team biographies.

## 13. Contact Page

Contact options:

- Sales: routes to Request Demo.
- Product/support: authenticated customers route to official support.
- Security: dedicated reporting instructions and response expectations.
- Privacy: data-rights/privacy contact.
- General/company: verified business contact.

The page states expected response windows only after operational ownership is
staffed. Email addresses, phone, office address, and hours are published only
after verification. A single generic form must not silently route security or
privacy matters into a sales CRM.

## 14. Blog and Content Strategy

### 14.1 Blog objectives

- answer practical recurring-collection operations questions;
- demonstrate domain understanding;
- support organic discovery;
- build trust through useful, non-coercive education;
- create solution/feature entry paths;
- support product updates and transparent release communication.

### 14.2 Categories

- Field Collection Operations
- Offline-First Work
- Customer Record Management
- Reports and Reconciliation
- Team and Branch Operations
- Security and Privacy
- Product Updates
- Customer Stories (verified only)

### 14.3 Article template

- breadcrumb;
- category and reviewed/updated date;
- descriptive H1;
- short answer/summary;
- table of contents for long articles;
- semantic headings;
- diagrams/screenshots with alternatives;
- author and reviewer;
- sourced claims;
- related product capability;
- relevant CTA;
- update history;
- related articles.

### 14.4 Editorial rules

- No generic AI-generated articles without named human review.
- No financial, legal, tax, compliance, or recovery advice.
- No keyword pages that merely restate the same content.
- Sources are authoritative and linked close to claims.
- Statistics retain source, geography, methodology, and date.
- Articles are reviewed at least annually or earlier when product/law changes.
- Outdated product content is updated, redirected, or archived with reason.
- Customer/customer-employee data never appears without written permission and
  minimization.

## 15. FAQ Page

Groups:

- Product basics
- Offline operation and sync
- Customers and Collections
- Teams, roles, and branches
- Reports and exports
- Security and privacy
- Pricing and onboarding
- Support and migration

Each answer:

- starts with a direct response;
- stays within 40–120 words unless complexity requires more;
- links to deeper evidence;
- identifies plan/release dependency;
- avoids legal/compliance guarantees;
- has an owner and review date in the CMS.

FAQ accordion controls are buttons with programmatic expanded state and remain
usable without client JavaScript through progressive enhancement where
practical.

## 16. Privacy Policy, Terms, and Cookie Policy

Legal text requires counsel approval and cannot be generated from this
functional specification.

### 16.1 Privacy Policy content requirements

- legal entity/controller identity and contact;
- categories of website and lead data;
- collection sources;
- purposes and lawful bases by region;
- processors and destinations;
- cookies/analytics/advertising;
- retention;
- international transfers;
- security summary without guarantees;
- rights and request process;
- children’s use;
- policy changes and effective date;
- India-first and expansion-specific notices.

### 16.2 Terms content requirements

- entity and eligibility;
- website/product description and non-lending scope;
- account and acceptable-use terms;
- subscription/order hierarchy;
- intellectual property;
- confidential information;
- data/customer responsibility;
- third-party services;
- warranties/disclaimers;
- liability and indemnity;
- suspension/termination;
- data export/retention;
- governing law/disputes;
- changes and contact.

### 16.3 Cookie Policy and consent

Explain cookie/category name, provider, purpose, duration, and first/third-party
status. Categories:

- strictly necessary;
- preferences;
- analytics;
- advertising.

Nonessential tags wait for an applicable consent signal. Visitors can reject as
easily as accept, make granular choices, and reopen Consent Preferences from
every page. Consent proof and policy version are retained according to legal
requirements.

Legal pages show version/effective date, table of contents, print-friendly
layout, previous material-change notice, and no conversion popups.

## 17. Request Demo Experience

### 17.1 Page objective

Collect only the information needed to qualify and route a demonstration while
setting accurate expectations.

### 17.2 Form fields

| Field | Required | Validation and purpose |
|---|---:|---|
| Name | Yes | 2–100 Unicode characters; contact identity |
| Company | Yes | 2–160 characters; organization context |
| Work email | Yes | Valid deliverable structure; no account-existence disclosure |
| Phone | Yes initially | E.164-capable country selector; 7–15 digits; contact coordination |
| Business type | Yes | Approved options plus “Other recurring collection business” |
| Number of Customers | Yes | Ranges: 1–100, 101–500, 501–2,000, 2,001–10,000, 10,001+ |
| City | Yes initially | 2–100 Unicode characters; sales routing |
| Message | No | 0–1,000 characters; no request for customer/financial data |

Business type options:

- Individual financier
- Daily/weekly collection business
- Finance company
- Chit fund collection operation
- Microfinance organization
- Field collection team
- Collection agency
- Recurring delivery/service business
- Other recurring collection business

### 17.3 Consent and form copy

- A required privacy acknowledgement links to Privacy Policy.
- Marketing communication consent is separate, optional, unchecked, and
  specific.
- Phone/SMS/WhatsApp consent is not bundled into demo processing.
- Helper text says: “Do not include customer names, account details, payment
  records, passwords, or other sensitive information.”
- Consent copy and retention are region-aware.

### 17.4 Form behavior

- Single-column form, maximum 640 dp.
- Use visible labels, appropriate autocomplete/input modes, and inline help.
- Validate on blur/submit, preserve values after recoverable errors, and show an
  error summary.
- Server performs validation, normalization, rate limiting, spam/bot defense,
  consent logging, and duplicate handling.
- Bot protection avoids inaccessible puzzles; use behavioral/server controls
  and an accessible challenge fallback.
- Submission is idempotent and disables repeat submission while pending.
- The response never reveals CRM or internal routing details.

### 17.5 Success

Confirmation H1: **Your demo request has been received.**

Show:

- reference identifier;
- what information was submitted, excluding sensitive values;
- truthful next step and response channel;
- add-to-calendar only when scheduling is integrated;
- links to Features, Security, and FAQ;
- ability to correct a mistake through Contact.

Do not claim a response time until sales operations approve one.

### 17.6 Failure states

- Field validation: identifies field and recovery.
- Duplicate/recent request: safe confirmation without creating repeated leads.
- Rate limit: retry guidance and alternate Contact route.
- Network/server: preserve entered values in memory, show retry, and do not
  claim receipt.
- CRM unavailable: queue server-side only when durable and disclose successful
  receipt accurately.

The thank-you URL does not contain lead data. It is `noindex`.

## 18. Login Redirect

`/login` is a stable marketing-domain route that:

1. states “Redirecting to Vasool OS sign in”;
2. redirects only to the allowlisted production application origin;
3. provides a visible fallback link;
4. never accepts an arbitrary destination URL;
5. preserves only allowlisted campaign/source parameters if policy permits;
6. sets `noindex`;
7. does not load advertising tags;
8. never captures credentials on the marketing origin.

If the application is unavailable, show service status/support guidance without
presenting a fake login form.

## 19. Security and Trust Page

### 19.1 Sections

- Security approach and shared responsibility
- Authentication and session architecture
- Role-based authorization and tenant isolation
- Mobile/offline data protection
- API and transport security
- Audit and operational monitoring
- Backup and recovery program
- Privacy by design
- Vulnerability reporting
- Security FAQ

### 19.2 Claim maturity

| Claim class | Publication rule |
|---|---|
| Design requirement | “Designed to…” or “Our security architecture requires…” |
| Implemented control | “Uses…” only after test/evidence and owner approval |
| Operational program | Include scope, frequency, and responsible process |
| Independent audit/certification | Name scope, issuer, date, validity, and link/evidence |
| Availability/performance | Publish only with defined measurement window and status evidence |

The page explicitly says the architecture document is a security baseline, not
a regulatory certification. Security questionnaires and detailed reports are
shared through controlled sales/security review, not public downloads
containing sensitive architecture.

## 20. Trust Content Governance

### 20.1 Testimonials and logos

Maintain a proof record containing permission, approved asset/quote, reviewer,
geography, use channels, and review/expiry. Logo presence does not imply an
endorsement beyond the written permission.

### 20.2 Case studies

Future case studies require:

- customer approval;
- baseline and comparison period;
- methodology and sample;
- product version;
- external factors/limitations;
- approved metrics;
- current review;
- accessible HTML summary.

Before verified case studies exist, publish practical product workflows and
security/design explanations—not fictional success stories.

### 20.3 Contact and company information

Only verified, monitored contact routes are published. A visible business
identity and responsive privacy/security channels take priority over decorative
trust badges.

## 21. CTA Strategy

### 21.1 CTA hierarchy

| Context | Primary | Secondary |
|---|---|---|
| Home | Request a demo | See how it works |
| Feature | See this workflow in a demo | Related solution |
| Solution | Request a tailored demo | Explore features |
| Pricing | Request plan details/demo | Compare features |
| Security | Discuss security requirements | Request a demo |
| Blog | See related capability | Request a demo |
| FAQ | Request a demo | Contact |
| Enterprise | Contact Sales | Review Security |

### 21.2 CTA rules

- One dominant CTA per viewport region.
- Use specific verbs; avoid “Submit”, “Learn more” when a clearer action exists.
- CTA destination matches expectation.
- Campaign query parameters never alter legal or product claims.
- Sticky mobile CTA appears only after the hero and never covers content,
  consent, chat, or form controls.
- Exit popups, countdown timers, fake scarcity, and preselected consent are
  prohibited.
- A/B tests cannot hide pricing terms, weaken consent, misstate availability, or
  create inaccessible variants.

## 22. Component Library

Components use Vasool OS semantic design tokens rather than raw colors or
one-off spacing.

### 22.1 Global

- Header (desktop/mobile)
- Mega menu / simple dropdown
- Mobile navigation drawer
- Footer
- Announcement bar
- Breadcrumb
- Locale selector
- Consent banner and preference center
- Skip link
- Page container and section wrapper

### 22.2 Content and conversion

- Hero
- Eyebrow/section heading
- Benefit/feature card
- Workflow stepper
- Solution card
- Screenshot/product frame
- Mobile device frame
- Dashboard preview
- Logo wall (verified only)
- Testimonial (verified only)
- Case study card (verified only)
- Security/trust card
- Pricing card
- Comparison table
- FAQ accordion
- CTA band
- Contact card
- Demo form
- Success confirmation

### 22.3 Editorial and SEO

- Article card
- Article metadata
- Author/reviewer block
- Table of contents
- Callout
- Definition
- Responsive data table
- Figure/caption
- Related content
- Share links using privacy-safe direct URLs
- Pagination

### 22.4 States

Every interactive component specifies default, hover, focus, active, loading,
disabled, error, success, reduced-motion, high-contrast, and translated states.
Content components define missing image, long title, no testimonial permission,
unavailable plan, and archived article behavior.

## 23. Visual Direction

- Premium through clarity, spacing, typography, and credible product imagery.
- Royal blue primary, cyan secondary, restrained green success, warm warning,
  and neutral gray surfaces from the Design System.
- Inter Variable for Latin/numeric; Noto Sans Tamil for Tamil.
- Rounded interface frames and subtle depth; avoid glossy fintech clichés.
- Real product UI over abstract 3D coins or cash imagery.
- Illustrations show people operating a business respectfully, not pursuing or
  pressuring Customers.
- Light theme is primary for marketing; dark sections may provide rhythm but
  must use documented dark tokens and pass contrast.
- Motion explains workflow and remains optional/reduced.

## 24. Responsive Layout Guidelines

| Class | Width | Grid | Margin | Gutter |
|---|---:|---:|---:|---:|
| Compact | 0–599 dp | 4 columns | 16 dp | 16 dp |
| Medium | 600–839 dp | 8 columns | 24 dp | 24 dp |
| Expanded | 840–1199 dp | 12 columns | 32 dp | 24 dp |
| Large | 1200–1599 dp | 12 columns | 40 dp | 24 dp |
| Extra large | 1600+ dp | 12 columns | 64 dp | 24 dp |

### 24.1 Content widths

- Page maximum: 1440 dp.
- Reading column: 720 dp.
- Form: 640 dp.
- Hero copy: 640 dp.
- Comparison table: 1200 dp before horizontal containment.

### 24.2 Reflow

- Hero: text first then product preview on compact; 5/7 columns on large.
- Benefit/feature cards: 1, 2, then 3 columns.
- Workflow: vertical ordered list on compact; horizontal only with enough width.
- Pricing: stacked cards; highlighted plan does not reorder reading sequence.
- Comparison: plan cards/feature groups on compact; semantic table at expanded.
- Footer: accordion groups on compact; multi-column on expanded.
- Screenshots: reserve dimensions, provide zoom/detail link when important, and
  never force horizontal page scrolling.
- Forms stay single-column; paired fields are avoided on compact.

### 24.3 Touch, zoom, and orientation

- Minimum target 48 × 48 dp.
- No essential hover-only content.
- 200% browser zoom reflows without loss.
- Landscape phone remains usable.
- Safe areas are respected.
- Sticky elements never obscure focused controls or legal/consent content.

## 25. SEO Specification

### 25.1 Technical indexing policy

- Production public content: index/follow when approved.
- Staging, preview, application, login redirect, thank-you, internal search,
  campaign duplicates, and form endpoints: `noindex` and access controlled where
  appropriate.
- `robots.txt` guides crawling but is not used to protect secrets.
- Each indexable page has one self-referencing canonical.
- Sitemaps contain only canonical, indexable, successful URLs with accurate
  `lastmod`.
- Broken/removed content returns correct `404`/`410`; moved content uses one-hop
  permanent redirects.
- Pagination and category pages have intentional index policy.
- Query parameters do not create indexable duplicate combinations.

### 25.2 URL rules

- lowercase ASCII slugs;
- hyphens, not underscores;
- short, descriptive, durable nouns;
- no dates in evergreen article URLs;
- no file extensions;
- no session, lead, PII, or tracking values in canonical URLs;
- trailing-slash policy is globally consistent.

### 25.3 Metadata matrix

| Page | Title pattern | Description intent |
|---|---|---|
| Home | `Vasool OS — Offline-First Collection Management` | Category, field speed, offline, owner visibility |
| Features | `Collection Management Features — Vasool OS` | Core feature groups and outcomes |
| Feature detail | `{Feature} for Recurring Collections — Vasool OS` | Unique workflow and audience |
| Solutions | `Collection Management Solutions — Vasool OS` | Operating models served |
| Solution detail | `{Audience} Collection Management — Vasool OS` | Segment problem and non-lending fit |
| Pricing | `Vasool OS Plans and Pricing` | Packages, comparison, contact |
| Security | `Security and Privacy at Vasool OS` | Verifiable architecture and practices |
| About | `About Vasool OS` | Mission and principles |
| Blog | `Collection Operations Resources — Vasool OS` | Editorial categories |
| Article | `{Article title} — Vasool OS` | Specific article benefit |
| Demo | `Request a Vasool OS Demo` | Expectations and qualification |

Titles are unique and generally stay within a readable search-result length;
descriptions are unique, compelling, accurate, and not treated as a guaranteed
display snippet.

### 25.4 Open Graph and social

Every shareable page defines:

- title;
- description;
- canonical URL;
- `website` or `article` type;
- 1200 × 630 image with safe text area;
- descriptive image alternative;
- site name;
- locale and alternate locales;
- article dates/author where relevant.

Twitter/X card uses `summary_large_image` when a meaningful image exists.
Generic fallback imagery contains brand and product category, not unverified
claims. Legal, login, thank-you, and consent pages do not need promotional OG
images.

### 25.5 Structured data

Use JSON-LD only when visible page content supports it:

- `Organization` on Home/About with verified legal/contact/social data;
- `WebSite` on Home;
- `SoftwareApplication` or `Product` on product/pricing pages only when required
  properties, availability, and offers are truthful;
- `Offer` only after actual public pricing/terms exist;
- `BreadcrumbList` on hierarchical pages;
- `Article`/`BlogPosting` on articles;
- `Person` for real authors;
- `VideoObject` for hosted product videos with transcripts/metadata.

Do not mark up fabricated ratings, testimonials, prices, availability, or
questions not visible to users. FAQ content should be designed for people;
FAQ rich-result eligibility is not assumed.

### 25.6 Content SEO

- One page owns one primary search intent.
- Internal links use descriptive anchor text.
- Feature and Solution pages cross-link only when contextually useful.
- Article hubs avoid thin tag archives.
- Images have descriptive filenames/captions where relevant.
- Claims answer the query early, then provide depth.
- Content uses Indian context initially without implying nationwide legal fit.
- Avoid doorway pages for every city/industry combination.

## 26. Robots and Sitemap Requirements

### 26.1 Robots

Production `robots.txt`:

- permits crawling of public assets/content;
- references the canonical sitemap;
- disallows crawl of internal preview/search/form-processing paths when useful;
- never lists sensitive administrative endpoints as a security measure;
- is environment specific so staging cannot become indexable.

Pages requiring `noindex` remain crawlable when crawlers must see the robots
meta directive; do not combine an unreadable robots disallow with an expected
page-level `noindex`.

### 26.2 Sitemap

Use separate logical sitemaps when content volume justifies it:

- core pages;
- feature/solution pages;
- blog articles;
- localized pages.

Exclude redirects, errors, duplicates, noindex pages, thank-you, login, search,
and parameterized URLs. Validate sitemap status/canonical/index policy in CI.

## 27. Performance Specification

### 27.1 Core Web Vitals budgets

Measured at the 75th percentile separately for mobile and desktop:

| Metric | Required good threshold | Internal target |
|---|---:|---:|
| Largest Contentful Paint | ≤ 2.5 s | ≤ 2.0 s |
| Interaction to Next Paint | ≤ 200 ms | ≤ 150 ms |
| Cumulative Layout Shift | ≤ 0.1 | ≤ 0.05 |

Supporting lab targets on representative mobile:

- Lighthouse Performance ≥ 90 for key templates;
- Total Blocking Time ≤ 200 ms;
- Speed Index ≤ 3.0 s;
- no unexpected layout shift from fonts, images, consent, or forms.

Field real-user monitoring is the release truth; lab checks are regression
guards.

### 27.2 Delivery strategy

- Static generation for Home, Features, Solutions, Pricing, About, FAQ, legal,
  and published Blog content where possible.
- Server rendering only when freshness/locale/consent requires it.
- Client components only for genuine interaction.
- CDN-cache public immutable assets and safely revalidated pages.
- HTML content and navigation remain useful before hydration.
- Preconnect only to essential approved origins.
- Third-party tags load by consent and priority, not at the expense of LCP/INP.

### 27.3 Image and media

- Use responsive sizes and modern formats with a compatible fallback.
- Declare width/height or aspect ratio.
- Prioritize only the actual LCP image.
- Lazy-load below-fold images/frames.
- Avoid loading mobile/desktop duplicate assets.
- Product screenshots are compressed, redacted, and visually readable.
- Videos use poster, captions, transcript, user-initiated playback, and adaptive
  delivery; no autoplay with sound.

### 27.4 Fonts and CSS

- Self-host/subset Inter and Noto Sans Tamil through the framework font
  optimization path.
- Preload only used critical weights/subsets.
- Use a metric-compatible fallback and `font-display` behavior that avoids
  invisible text/layout shift.
- Generate critical CSS through normal framework build; remove unused styles.
- Marketing experiments cannot add unbounded CSS or duplicate design systems.

### 27.5 JavaScript and third parties

- Initial route JavaScript budget: 150 KiB gzip first-party target, excluding
  framework runtime only when separately reported.
- No general animation, carousel, form, or FAQ dependency when platform
  primitives suffice.
- Analytics/tag manager/clarity/pixel are consent-gated and performance
  monitored.
- Chat, scheduling, video, maps, and social embeds use click-to-load or lighter
  facades.
- Bundle analysis and per-route budget run in CI.

## 28. Accessibility Specification

Target: WCAG 2.2 Level AA for every responsive variation and complete process.

### 28.1 Content and structure

- Unique descriptive page titles and one H1.
- Landmark regions and semantic heading hierarchy.
- Skip link to main content.
- Link purpose understandable in context.
- Plain language, defined domain terms, and no image-only text.
- Every informative image has useful alt text; decorative images are ignored.
- Product screenshots have nearby explanation or long description.
- Captions and transcripts for video/audio; audio description where visual
  information is not otherwise provided.

### 28.2 Interaction

- All controls keyboard operable with visible unclipped focus.
- Menus, accordions, dialogs, carousels, forms, and consent controls expose
  correct name, role, state, and relationships.
- No focus trap except correctly managed modal context.
- Focus returns after overlay close and moves to error/confirmation headings
  when appropriate.
- Dragging/swiping has button alternatives.
- No autoplay, flashing, or time-limited content without control.
- Reduced-motion preference removes nonessential movement.

### 28.3 Visual

- Normal text contrast ≥ 4.5:1; large text and essential graphics ≥ 3:1.
- 48 × 48 dp targets.
- Color never carries meaning alone.
- Text reflows at 400% viewport zoom equivalent and supports 200% text resize.
- User text spacing overrides do not break content.
- Focus indicator follows the Design System 3 px token.
- High-contrast/forced-colors testing is required.

### 28.4 Forms and authentication

- Visible labels and purpose-specific autocomplete.
- Required status and format in text.
- Error summary and field-linked messages.
- Suggestions preserve valid input.
- No inaccessible CAPTCHA-only path.
- Consent choices are equally operable and understandable.
- Login redirect does not introduce cognitive-function tests or block password
  managers in the application.

### 28.5 Accessibility checklist

- [ ] Automated checks pass all templates/states.
- [ ] Keyboard-only navigation completes every route and form.
- [ ] Screen-reader tests cover header, menus, FAQ, Pricing, Blog, consent, and
      Request Demo.
- [ ] 320 CSS px, 200% text, and 400% zoom/reflow pass.
- [ ] Light, dark sections, high contrast, and forced colors pass.
- [ ] English and Tamil samples do not clip or change reading order.
- [ ] Video has captions, transcript, keyboard controls, and reduced motion.
- [ ] Analytics do not depend on inaccessible interaction.
- [ ] Manual accessibility review is part of release acceptance.

## 29. Analytics, Attribution, and Consent

### 29.1 Tool posture

| Tool | Purpose | Default |
|---|---|---|
| Google Analytics 4 | Aggregated site/funnel measurement | Consent-gated where required; no user-provided lead fields |
| Google Tag Manager | Govern approved tags and consent behavior | Minimal container with change control |
| Microsoft Clarity | UX diagnostics/session replay | Off until privacy/security review, consent, masking, and sampling |
| Meta Pixel | Paid campaign attribution | Optional; off until campaign need, consent, and legal approval |
| First-party RUM | Core Web Vitals and technical reliability | Privacy-minimized; separate from advertising |

No tool receives Customer data from the Vasool OS product, demo field values,
free-form messages, credentials, or sensitive URL parameters.

### 29.2 Event taxonomy

```text
page_view
nav_click
cta_click
feature_view
solution_view
pricing_view
pricing_plan_interest
faq_expand
blog_article_view
demo_form_view
demo_form_start
demo_validation_error
demo_submit_attempt
demo_submit_success
demo_submit_failure
contact_route_click
login_redirect_click
consent_choice
web_vital
```

Allowed properties:

- page template and stable route ID;
- CTA ID/location;
- feature/solution/plan ID;
- viewport class;
- locale/region;
- consent state/category;
- referrer channel/campaign after sanitization;
- validation error field ID, never value;
- performance metric/name/value bucket.

Prohibited properties:

- name, company, email, phone, city, message;
- Customer or Collection information;
- raw search terms/free-form text;
- authentication identifiers;
- full IP or precise location in product analytics;
- document/file names;
- sensitive query parameters.

### 29.3 Attribution

- Capture approved UTM parameters and click identifiers server-side/first-party
  according to consent and retention policy.
- Sanitize and allowlist values.
- Store first-touch and last-touch separately.
- Tie lead attribution to a server-generated lead reference, not exposed PII in
  analytics.
- Do not overwrite a direct/known source without documented rules.
- CRM and analytics reconciliation use aggregate or pseudonymous identifiers.
- Organic, referral, paid, partner, direct, and unknown remain distinct.

### 29.4 Consent implementation

- Default nonessential categories according to region/legal decision before
  tags fire.
- Consent UI exposes accept, reject, and manage choices.
- Google consent signals reflect the visitor’s actual choice.
- Tag Manager tags declare consent requirements.
- Changing/revoking consent stops future nonessential collection and updates
  stored choice.
- Consent version/time/region are auditable without creating a shadow profile.
- GPC/DNT handling follows approved policy.

### 29.5 Experimentation

Experiments have hypothesis, metric, guardrails, sample/running limits, owner,
and decision record. Guardrails include lead quality, accessibility, Core Web
Vitals, consent, bounce, and support complaints. Variants do not cloak content
from search engines or create indexable duplicate URLs.

## 30. International Expansion

### 30.1 Architecture

- All copy comes from locale-aware content, not embedded in images.
- Layout supports longer labels, RTL, regional formats, and multiple scripts.
- Country, language, timezone, phone, currency, and number formats are separate.
- Locale selection is explicit; do not redirect solely by IP.
- Remember preference with necessary/functional storage according to policy.
- Forms use international names, addresses, phones, and Unicode validation.

### 30.2 India-first content

- English is initial public language; Tamil is the first planned additional
  language subject to human editorial review.
- Indian currency/number examples are used only where the visitor’s locale is
  clear.
- Phone input defaults to India without preventing other country codes.
- Industry examples reflect Indian operations without claiming universal legal
  fit.
- India privacy, telemarketing, consent, and sector-specific content require
  counsel review before launch.

### 30.3 Expansion gate

Before launching a new region:

- validate product/legal fit and restricted audiences;
- localize, do not merely translate;
- approve claims, pricing, taxes, legal entity, support, and contact routes;
- implement locale URLs/canonicals/hreflang/sitemaps;
- configure consent and analytics by region;
- test local search terminology without violating non-lending scope;
- verify performance from regional infrastructure;
- complete native-language accessibility and editorial review.

## 31. Content Operations and CMS

### 31.1 Content types

- Page
- Feature
- Solution
- Pricing plan/entitlement
- FAQ
- Article/category
- Author/reviewer
- Testimonial/proof
- Case study
- Product screenshot/media
- Legal document
- Redirect
- Release/availability status

### 31.2 Required metadata

Every publishable item has:

- stable ID and slug;
- title/summary/body;
- locale/region;
- owner/reviewer;
- draft/review/approved/published/archived state;
- created/updated/published/review dates;
- SEO title/description/canonical/index setting;
- OG image/alternative;
- related content/CTA;
- claim sources;
- product availability;
- legal/security review flags;
- redirect/replacement when archived.

### 31.3 Publishing workflow

```text
Draft
→ Product/content review
→ Domain/claim review
→ Legal/privacy/security review when triggered
→ Accessibility/SEO preview
→ Approval
→ Scheduled/published
→ Monitored
→ Periodic review
→ Updated, redirected, or archived
```

CMS preview is authenticated and `noindex`. Production publication uses
versioned content and rollback. Legal pages require dual approval.

## 32. Privacy and Website Security

- Collect minimum lead and analytics data.
- Enforce HTTPS, HSTS, secure headers, CSP, MIME protection, referrer policy,
  permissions policy, and frame restrictions.
- Forms use server validation, CSRF protection where relevant, rate limits,
  bot/abuse detection, idempotency, and output encoding.
- Marketing CMS/admin uses MFA, least privilege, SSO when available, review,
  audit, and timely access removal.
- Secrets remain in managed server configuration and never reach client bundles.
- Dependencies, third-party scripts, DNS, domain, certificates, redirects, and
  forms are monitored.
- Form/CRM/webhook processing uses signed/authenticated server integrations with
  retry and dead-letter handling.
- Logs redact lead values and consent-sensitive data.
- Preview/staging cannot access production lead data.
- Security reporting has a maintained path and coordinated-disclosure process.

## 33. Performance Checklist

- [ ] All public routes have an explicit rendering/cache strategy.
- [ ] LCP, INP, and CLS pass field thresholds at p75 by device class.
- [ ] Key templates meet lab budgets before release.
- [ ] Hero/LCP asset is correctly sized, compressed, and prioritized.
- [ ] Below-fold images/media are lazy loaded with reserved space.
- [ ] Fonts are self-hosted/subset with stable fallback metrics.
- [ ] Route JavaScript and third-party budgets pass CI.
- [ ] Consent/tag manager does not create layout shift or block interaction.
- [ ] Static content remains useful before hydration.
- [ ] CDN and cache headers are tested for content and legal freshness.
- [ ] 404/500/form fallback pages are lightweight.
- [ ] Real-user monitoring alerts on sustained regression.

## 34. SEO Checklist

- [ ] One search intent, unique title, description, H1, canonical per page.
- [ ] Index/noindex policy matches environment and route purpose.
- [ ] Sitemap contains only canonical indexable `200` URLs.
- [ ] Robots references sitemap and does not masquerade as access control.
- [ ] Internal links are crawlable and descriptive.
- [ ] Redirect chains, soft 404s, duplicate parameters, and orphan pages are
      absent.
- [ ] Structured data matches visible verified content and passes validation.
- [ ] OG/social metadata and image alternatives are complete.
- [ ] Breadcrumbs and article author/review dates are accurate.
- [ ] International pages use reciprocal hreflang and localized canonicals.
- [ ] Search Console/Bing ownership, sitemap, indexing, and CWV are monitored.
- [ ] Content claims, dates, product status, and links have review ownership.

## 35. Production Readiness and Testing

### 35.1 Functional

- Header, menus, footer, breadcrumbs, links, filters, FAQ, Pricing comparison,
  consent, Demo, Contact, Login redirect, errors, and localized routes work
  without dead ends.
- Forms cover validation, spam, duplicate, retry, CRM failure, success, and
  idempotency.
- Every CTA produces the intended destination/event.

### 35.2 Content

- Product/category language passes canonical-domain review.
- No invented price, customer, metric, certification, award, or company fact.
- Every screenshot matches current availability and is privacy-safe.
- Legal and consent copy is approved.
- English content has editorial review; translated content has native review.

### 35.3 Technical

- Production build, type checks, tests, linting, broken-link scan, HTML
  validation, structured-data validation, sitemap validation, bundle budgets,
  Lighthouse, and accessibility checks pass.
- Supported current browsers and representative mobile devices pass.
- CDN caching, invalidation, redirects, headers, CSP reporting, analytics,
  consent, and monitoring pass in production-like staging.

### 35.4 Release gates

- Marketing domain, DNS, TLS, email authentication, and ownership are controlled
  by the business.
- Analytics/CRM processors and data agreements are approved.
- Privacy/security/contact routes have staffed owners.
- Incident, form-delivery, rollback, and content-correction runbooks exist.
- Search monitoring and post-launch CWV/lead-quality review are scheduled.

## 36. Delivery Sequence

1. **Foundation:** Home, Features hub, Solutions hub, Pricing packaging, About,
   Contact, FAQ, Demo, Privacy/Terms/Cookies, Login redirect, SEO/consent.
2. **Evidence:** Real product previews, Security page, feature/solution detail
   pages, verified product availability.
3. **Editorial:** Blog, author/reviewer workflow, content monitoring.
4. **Commercial maturity:** Approved public prices, scheduling, case studies,
   testimonials, onboarding content.
5. **Expansion:** Tamil/locale architecture, regional legal/consent, localized
   SEO and support.
6. **Self-service:** Free trial and onboarding only after entitlement, abuse,
   billing, support, data lifecycle, and security gates pass.

## 37. Decisions Requiring Approval

- Production marketing and application origins.
- Next.js rendering/hosting/CDN architecture.
- CMS and editorial workflow.
- Public brand promise/tagline.
- Commercial amounts, limits, billing basis, taxes, trial, and cancellation.
- Exact initial industry targeting and paid-keyword exclusions.
- Demo response ownership, CRM, retention, and scheduling.
- Consent platform, regional policy, and analytics tool activation.
- Public security claims and vulnerability-reporting route.
- Legal entity/contact details and legal documents.
- Product screenshot/release-status registry.
- International locale URL migration trigger.

Unapproved decisions remain absent from the published site; they are not shown
as disabled, fictional, or vague production content.

## 38. Final Handoff Checklist

- [ ] The product is immediately understandable as recurring collection
      management.
- [ ] Non-lending and respectful-use boundaries are preserved across audiences.
- [ ] Sitemap, navigation, pages, content outlines, and CTA paths are complete.
- [ ] Starter, Professional, and Enterprise packaging contains no invented
      commercial terms.
- [ ] Demo collection is minimal, consented, validated, secure, and recoverable.
- [ ] Testimonials, logos, case studies, and security claims require evidence.
- [ ] SEO metadata, canonicals, sitemap, robots, structured data, and internal
      linking are specified.
- [ ] Core Web Vitals, static delivery, images, fonts, CDN, and script budgets
      are measurable.
- [ ] GA4, GTM, Clarity, Meta Pixel, attribution, and consent have governed
      activation rules.
- [ ] Responsive, accessibility, localization, and international expansion
      behavior are implementation-ready.
- [ ] Legal, privacy, security, content, and release ownership is explicit.
- [ ] No implementation code is authorized by this document.

## 39. External Standards and Implementation References

- [WCAG 2.2](https://www.w3.org/TR/WCAG22/) is the accessibility
  conformance baseline.
- Google Search Central governs current
  [crawling/indexing](https://developers.google.com/search/docs/crawling-indexing),
  [canonical](https://developers.google.com/search/docs/crawling-indexing/consolidate-duplicate-urls),
  [sitemap](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap),
  and
  [structured-data](https://developers.google.com/search/docs/appearance/structured-data/sd-policies)
  implementation.
- Current [Core Web Vitals](https://web.dev/articles/vitals) definitions and
  thresholds are verified before each release.
- Current Next.js documentation governs
  [metadata/Open Graph](https://nextjs.org/docs/app/getting-started/metadata-and-og-images),
  [font optimization](https://nextjs.org/docs/app/getting-started/fonts), and
  [production checks](https://nextjs.org/docs/app/guides/production-checklist).
- Current
  [consent-tool documentation](https://developers.google.com/tag-platform/security/guides/consent)
  is subordinate to applicable law and the approved privacy policy.

References guide implementation; they do not override Vasool OS product,
security, privacy, or claim-governance requirements.
