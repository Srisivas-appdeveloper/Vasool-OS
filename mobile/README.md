# Vasool OS Mobile Foundation

This package contains the Flutter foundation for Vasool OS. It intentionally contains no authentication forms, dashboard metrics, Customer behavior, Collection behavior, reports, or other business rules.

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
├── features/         Isolated feature roots; business features are empty
├── l10n/             English and Tamil ARB resources
└── shared/
    ├── design_system/ Reusable Material 3 components and tokens
    └── presentation/  Cross-feature presentation boundaries
```

Dependencies point inward. Features may depend on `core` contracts and `shared` UI, while `core` never imports a feature.

## Bootstrap

`AppBootstrap` initializes secure storage, the encrypted Hive boxes, the pending mutation queue, session management, logging, and Dio before `runApp`.

Runtime configuration uses Dart defines:

```bash
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=https://api.example.test
```

`ENABLE_CERTIFICATE_PINNING=true` fails closed unless bootstrap receives a `PinnedCertificateContextFactory` containing reviewed certificate bytes. Development uses the platform trust store.

## Offline Contract

- reads are served from feature-owned local repositories;
- local writes complete before synchronization;
- pending mutations are encrypted in Hive;
- every mutation carries a caller-owned stable identifier;
- retry and duplicate handling are transport requirements;
- conflicts use a domain-specific `ConflictResolver`;
- background execution depends on the `BackgroundSyncService` interface;
- no generic last-write-wins implementation exists.

Typed Hive adapters are intentionally absent because no business models exist yet. Adding a persistence model or generator requires the database design and an ADR.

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

## Brand Assets

The launcher-icons package is installed, but launcher-icon generation is deliberately gated on an approved 1024×1024 brand source image. Default generated platform icons remain in place until `branding/` provides that reviewed asset. Native splash colors are configured and can accept the same approved mark later.
