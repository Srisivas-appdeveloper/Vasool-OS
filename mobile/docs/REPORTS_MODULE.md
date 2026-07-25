# Reports Module

## Scope

The reports module owns nine report screens, their filters, charts, the
customer ledger, and the export abstraction. It does not own Settings or a
real export implementation; those arrive in later sprints.

Report types this sprint: Daily/Weekly/Monthly Collection, Customer Ledger,
Outstanding, Missed Collections, Collector Performance (placeholder), Cash
Summary, and Payment History.

## Architecture

- `domain` defines immutable report entities (`ReportSummary`,
  `ReportDateRange`, `ReportQuery`/`ReportFilter`, `TrendPoint`,
  `AmountBreakdown`, `OutstandingEntry`, `CustomerLedger`,
  `CollectorPerformanceEntry`), the `ReportRepository` contract, a separate
  `ReportExportService` contract, and one use case per query.
- `data` implements `ReportRepository` by aggregating the existing customer
  and collection repositories on device — it never touches Hive or the
  network directly. `ReportSummaryModel` defines the JSON shape shared by the
  local cache and a future reports API.
- `presentation` exposes Riverpod controllers and Material 3 screens. Screens
  depend on use cases only, so a backend-backed repository slots in later
  without UI changes.

Five of the nine report types (Daily/Weekly/Monthly Collection, Missed
Collections, Payment History) share one `CollectionReportPage` and one
`CollectionReportController` family keyed by `ReportType` — the type only
selects the default period and a pinned filter (e.g. Missed Collections
starts with the missed status checked). Outstanding, Cash Summary, Collector
Performance, and Customer Ledger each have their own page because their data
shape differs (customers vs. aggregates vs. a single ledger).

## Listings and large datasets

Like the dashboard module, report listings fetch the matching collections or
customers in full for the requested range and filter/sort/paginate in
memory. That is appropriate for a device-local dataset and keeps the
`ReportQuery`/`OutstandingQuery` contracts pagination-ready; a backend-backed
implementation can push filtering into a real query later without changing
the domain contract or any screen.

## Filters

`ReportFilterSheet` covers customer (inline search-and-pick), collector ("my
collections only" — there's no collector directory yet, so this is the only
honest interpretation of a collector filter today), collection status, and
payment method. The period itself (Today, Yesterday, This Week, Last Week,
This Month, Last Month, Custom) is chosen separately via
`ReportDateRangePicker`, reused across every report screen.

## Collector Performance (placeholder)

There is no collector/team directory in the app yet, so this report groups
collections by `collectorId` and shows whichever collector IDs actually
appear in local data — in practice, the signed-in collector. The page says
so explicitly. A future Team module can populate genuinely multiple rows
through the same `ReportRepository.getCollectorPerformance` contract without
any screen changes.

## Customer Ledger

Reached from the Outstanding Report, a recent activity deep link, or bare
from the reports hub — in which case `CustomerLedgerPage` shows an inline
customer search before rendering the ledger. It intentionally doesn't reuse
the customer module's own search page, which isn't built to hand back a
picked customer. Loan amount, total paid, outstanding balance, and balance
are read directly from the customer's own loan totals; the collection
history/payment timeline is derived from that customer's collections. Notes
are shown read-only.

## Export architecture

`ReportExportService` (export/share/emailReport) is a separate abstraction
from `ReportRepository`, since exporting is a different concern from reading
data. The default `UnavailableReportExportService` always returns an
unsuccessful `ReportExportResult` without throwing, so the provider graph is
wired end to end. `ExportButton` stays disabled everywhere this sprint — the
UI never depends on a specific export implementation, and a future sprint
only needs to override `reportExportServiceProvider` with a real PDF/Excel/
CSV generator.

## Charts

Two generic chart widgets cover all six requested chart types:
`ReportTrendChart` (Daily/Weekly/Monthly Collection Trend) and
`ReportDistributionChart` (Outstanding Breakdown, Payment Status Breakdown,
Cash Summary). `CustomerGrowthChart` is a third, purpose-built widget since
its shape (cumulative count, not currency) differs. All three are
dependency-free bar charts, matching the approach used in the dashboard
module, and every chart resolves through its own `autoDispose` provider so
it only computes once its card is built.

## Accessibility

Report and summary cards expose merged semantics labels; loading states
announce via live regions; quick actions and cards keep a minimum 48dp touch
target; charts derive colors from the active color scheme so they respect
dark mode and high contrast.

## Verification

Tests cover date-range resolution (including Yesterday/Last Week/Last Month
and a year-boundary rollover), summary aggregation (including the cache
fallback and failure path), collection-report filtering by type/customer/
collector/sort/pagination, outstanding report search/sort/overdue detection,
customer ledger assembly, collector performance grouping, cash summary and
distribution bucketing, trend and customer-growth bucketing, controller
state transitions for both list controllers, widget rendering, and GoRouter
navigation from the reports hub to each report page (including the disabled
export button and the collector performance placeholder note).
