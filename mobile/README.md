# Vasool OS Mobile Foundation

This package contains the Flutter foundation, production authentication
boundary, and offline-first Customer Module for Vasool OS. Dashboard metrics,
Collection behavior, reports, and other collection-domain rules are not
implemented yet.

## Toolchain

- Flutter 3.44.7 stable
- Dart 3.12.2
- Android and iOS targets

The package lock is committed. CI resolves from `pubspec.lock`; dependency upgrades must be reviewed separately.

## Architecture

```text
lib/
├── core/
│   ├── config/       Build configuration and locale state
│   ├── constants/    Stable application constants
│   ├── network/      Dio client, token interception, network monitor
│   ├── providers/    Riverpod dependency graph
│   ├── router/       Go Router routes and authentication redirect
│   ├── security/     Sessions, certificate contexts, device identity
│   ├── services/     Platform-facing service boundaries
│   ├── storage/      Encrypted Hive, repositories, and sync contracts
│   ├── theme/        Material 3 light/dark/system themes
│   ├── utils/        Date and currency formatting
│   └── widgets/      Core responsive composition
├── features/         Feature-first Clean Architecture modules
│   └── authentication/
│       ├── data/     API/secure-storage data sources, DTOs, repository
│       ├── domain/   Entities, repository contract, and use cases
│       └── presentation/ Riverpod state, login/splash UI, logout action
│   └── customer/
│       ├── data/     Encrypted-Hive data source and repository implementation
│       ├── domain/   Customer/loan entities, contracts, use cases, validation
│       └── presentation/ Riverpod controllers, responsive pages, and widgets
├── l10n/             English and Tamil ARB resources
└── shared/
    ├── design_system/ Reusable Material 3 components and tokens
    └── presentation/  Cross-feature presentation boundaries
```

Dependencies point inward within each feature: presentation depends on domain;
data implements domain contracts; domain has no Flutter, Dio, or storage
dependency. App composition in the router connects feature pages to core
navigation, while reusable core services remain independent of feature
implementation details.

## Bootstrap

`AppBootstrap` initializes secure storage, the encrypted Hive boxes, the pending mutation queue, session management, logging, and Dio before `runApp`.

Runtime configuration uses Dart defines:

```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=https://api.example.test
```

`ENABLE_CERTIFICATE_PINNING=true` fails closed unless bootstrap receives a `PinnedCertificateContextFactory` containing reviewed certificate bytes. Development uses the platform trust store.

## Authentication Contract

Authentication is backend-ready and contains no mock login path. The configured
API must implement:

- `POST /v1/auth/login`
- `POST /v1/auth/refresh`
- `POST /v1/auth/logout`

Wire fields use `snake_case`. Login returns a user and token object; tokens
include `access_token`, `refresh_token`, `access_token_expires_at`, and an
optional `refresh_token_expires_at`. The UI depends only on domain use cases, so
the transport can be replaced without changing the login or splash pages.

Access and refresh tokens are stored only through Flutter Secure Storage. The
authenticated user snapshot is stored separately in the same secure boundary.
Startup restores the local session, refreshes near-expiry access tokens when
online, and remains usable with local data during a transient refresh outage.
The controller retries refresh in the background, signs out when refresh
credentials expire, and synchronizes Go Router guards immediately.

The Dio interceptor:

- omits bearer credentials from login, refresh, and logout requests;
- adds the current access token to protected requests;
- performs one coordinated refresh after a `401`;
- retries the failed request once;
- invalidates the application session when refresh credentials are rejected;
- avoids repeated refresh rotation when concurrent requests receive `401`.

Remote logout is best effort, but local credentials are always cleared. No
password or token value is written to application logs.

## Offline Contract

- reads are served from feature-owned local repositories;
- local writes complete before synchronization;
- pending mutations are encrypted in Hive;
- every mutation carries a caller-owned stable identifier;
- retry and duplicate handling are transport requirements;
- conflicts use a domain-specific `ConflictResolver`;
- background execution depends on the `BackgroundSyncService` interface;
- no generic last-write-wins implementation exists.

Customer snapshots are JSON encoded inside the encrypted Hive customer box.
Repository consumers do not depend on Hive, and every local mutation is added
to the encrypted pending queue for future API synchronization. Money is stored
as integer paise, deletion is soft, and Aadhaar/PAN values are masked wherever
they are displayed.

See [Customer Module](docs/CUSTOMER_MODULE.md) for its contracts, data flow,
routes, validation rules, and extension points.

## Localization

English and Tamil are configured through Flutter `gen_l10n`. Add languages by creating another ARB file and extending the locale allowlist.

Google Fonts runtime fetching is disabled during bootstrap so typography never adds a network dependency. Release typography must be bundled under `assets/fonts/` before a Google font is activated in `AppTheme`.

## Code Generation

```bash
flutter gen-l10n
dart run build_runner build
```

Generated Freezed and JSON files are committed so consumers and CI use the same source state.

## Validation

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test --coverage
```

Run the device smoke test separately:

```bash
flutter test integration_test
```

Authentication repository tests cover login persistence, API error mapping,
near-expiry refresh, offline restoration, expired refresh credentials, logout
cleanup, and JSON wire contracts.

Customer tests cover validation, serialization, encrypted-store data-source
behavior, repository search/pagination, duplicate prevention, sync mutations,
soft deletion, and reusable card rendering.

## Development Roadmap

- [x] Flutter foundation
- [x] Authentication
- [x] Customers
- [ ] Collections
- [ ] Dashboard
- [ ] Reports
- [ ] Settings
- [ ] Backend integration
- [ ] Offline synchronization engine
- [ ] Production polish

## Brand Assets

The launcher-icons package is installed, but launcher-icon generation is deliberately gated on an approved 1024×1024 brand source image. Default generated platform icons remain in place until `branding/` provides that reviewed asset. Native splash colors are configured and can accept the same approved mark later.
