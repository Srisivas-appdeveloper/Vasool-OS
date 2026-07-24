# Customer Module

## Scope

Sprint 1 implements customer list, details, search, filter, add, edit, and
soft-delete behavior. It includes the customer profile, address, contact and
identity fields, loan terms, account summary, notes, and a payment-history
boundary. Collection transactions are intentionally not implemented.

## Architecture

```text
Pages and widgets
       │
Riverpod controllers
       │
Domain use cases
       │
CustomerRepository interface
       │
CustomerRepositoryImpl
       ├── HiveCustomerLocalDataSource
       └── PendingChangesQueue
```

The presentation layer never imports Hive or a transport client. Replacing or
augmenting the repository with a remote API therefore requires no page changes.
The authenticated business identifier is injected at composition time and is
attached to every pending synchronization mutation.

## Offline Data Contract

- Customer snapshots use stable UUID v4 identifiers.
- Hive keys are namespaced by the authenticated business ID; a shared device
  cannot read another tenant's local customer records.
- Amounts are stored as integer paise; the UI converts them to localized rupees.
- The dedicated Hive box uses the application AES key already held in secure
  storage.
- Create and update operations persist locally before queuing a mutation.
- Delete is a recoverable soft delete with an inactive status and UTC
  `deletedAt`; deleted records are excluded from normal reads.
- Pending mutations include a unique mutation ID, business ID, entity ID,
  operation, payload, and UTC occurrence time.
- Duplicate active mobile numbers are rejected locally.
- Logs include operation metadata but never names, phone numbers, identity
  numbers, addresses, notes, or financial values.

The future API repository must preserve these semantics, use idempotency keys
derived from mutation IDs, and reconcile server revisions without exposing
transport state to pages.

## Routes

| Route | Purpose |
| --- | --- |
| `/customers` | Paginated customer list |
| `/customers/search` | Debounced local search |
| `/customers/new` | Add customer |
| `/customers/:customerId` | Customer details |
| `/customers/:customerId/edit` | Edit customer |

All routes remain under the authenticated GoRouter shell and retain responsive
bottom-navigation or navigation-rail behavior.

## Validation and Privacy

Names accept Unicode letters. Indian mobile numbers, PIN codes, optional
Aadhaar, optional PAN, email, positive loan/collection amounts, interest range,
and date order are validated before save. Aadhaar and PAN values are only shown
through masked domain getters. A production backend must additionally encrypt
or tokenize regulated identity fields and apply tenant-level authorization.

## Testing

Run:

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

Device verification should cover light/dark themes, Tamil text scaling,
compact phone layout, tablet grid layout, offline create/edit/delete, process
restart persistence, and later synchronization when the API adapter is added.
