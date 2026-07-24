# Collection Module

## Scope

The collection module owns scheduled collection occurrences, payment capture,
collection status transitions, search and operational views, and the local
outbox boundary. It does not own reporting screens or remote synchronization.

## Architecture

- `domain` defines immutable collection entities, queries, validation,
  repository contracts, policies, and use cases.
- `data` persists tenant-scoped JSON records in the encrypted Hive collections
  box and translates them through `CollectionModel`.
- `presentation` exposes Riverpod controllers and Material 3 screens. UI code
  depends on use cases and never selects Hive or a future API directly.
- Every locally created or changed collection is added to the shared
  `PendingChangesQueue`. A future sync worker can upload these mutations without
  changing screens or domain use cases.

## Status transitions

`pending`, `partial`, and `missed` occurrences can accept a payment. A full
payment becomes `paid`; a smaller payment becomes `partial`. Missed and
cancelled actions require a note under the default policy. Paid and cancelled
records are terminal in the mobile domain.

Payments use integer minor units. The amount must be positive and cannot exceed
the remaining amount. Saving a payment adjusts the associated customer's paid,
outstanding, and balance totals in the same repository workflow.

## Offline behavior

Collections are namespaced by business ID in encrypted Hive storage. Local
writes are immediately usable and never wait for network access. Each collection
tracks `pending`, `synced`, or `failed` sync state; failed records expose retry,
which returns them to the pending outbox.

## Scheduling

Daily, weekly, and monthly plans materialize an occurrence on demand for the
selected date. Monthly plans use the final day of shorter months when needed.
Custom schedules are intentionally not guessed: they require a future explicit
recurrence contract.

## Verification

Tests cover exact amount validation, tenant storage isolation, full and partial
payments, missed payments, invalid overpayment, and status widget rendering.
