import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/sync_after_login.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

import 'sync_after_login_test_fakes.dart';

void main() {
  late StubSettingsRepository settingsRepository;
  late StubBusinessUserRepository businessUserRepository;
  late FakeCustomerApiService customerApiService;
  late FakeCollectionApiService collectionApiService;
  late FakeCustomerLocalDataSource customerLocalDataSource;
  late FakeCollectionLocalDataSource collectionLocalDataSource;
  late RecordingLogger logger;
  late int invalidateCalls;
  late SyncAfterLogin syncAfterLogin;

  setUp(() {
    settingsRepository = StubSettingsRepository();
    businessUserRepository = StubBusinessUserRepository();
    customerApiService = FakeCustomerApiService();
    collectionApiService = FakeCollectionApiService();
    customerLocalDataSource = FakeCustomerLocalDataSource();
    collectionLocalDataSource = FakeCollectionLocalDataSource();
    logger = RecordingLogger();
    invalidateCalls = 0;
    syncAfterLogin = SyncAfterLogin(
      settingsRepository: settingsRepository,
      businessUserRepository: businessUserRepository,
      customerApiService: customerApiService,
      collectionApiService: collectionApiService,
      customerLocalDataSource: customerLocalDataSource,
      collectionLocalDataSource: collectionLocalDataSource,
      invalidateApp: () => invalidateCalls += 1,
      logger: logger,
    );
  });

  test('downloads customers and collections into the local database', () async {
    customerApiService.documents = <Map<String, Object?>>[
      buildCustomerDoc('c1'),
      buildCustomerDoc('c2', name: 'Suresh'),
    ];
    collectionApiService.documents = <Map<String, Object?>>[
      buildCollectionDoc('col1', 'c1'),
    ];

    await syncAfterLogin.call();

    expect(settingsRepository.refreshCalls, 1);
    expect(businessUserRepository.refreshCalls, 1);
    expect(customerLocalDataSource.stored.map((m) => m.customer.id), <String>[
      'c1',
      'c2',
    ]);
    expect(
      customerLocalDataSource.stored.first.customer.fullName,
      'Ramesh Kumar',
    );
    expect(
      customerLocalDataSource.stored.first.customer.loan.loanAmountMinor,
      1000000,
    );
    expect(collectionLocalDataSource.stored.single.collection.id, 'col1');
    expect(invalidateCalls, 1);
  });

  test('marks downloaded collections as synced so they never re-upload', () async {
    collectionApiService.documents = <Map<String, Object?>>[
      buildCollectionDoc('col1', 'c1'),
    ];

    await syncAfterLogin.call();

    final Collection saved = collectionLocalDataSource.stored.single.collection;
    expect(saved.syncStatus, CollectionSyncStatus.synced);
    expect(saved.lastSyncError, isNull);
    expect(saved.syncAttemptCount, 0);
  });

  test('a backend failure never throws and still refreshes the UI', () async {
    customerApiService.failure = StateError('server down');
    collectionApiService.failure = StateError('server down');

    await expectLater(syncAfterLogin.call(), completes);

    expect(customerLocalDataSource.stored, isEmpty);
    expect(logger.warnings, isNotEmpty);
    expect(invalidateCalls, 1);
  });

  test('one corrupt document does not abort the rest of the download', () async {
    customerApiService.documents = <Map<String, Object?>>[
      <String, Object?>{'id': 'broken'}, // missing every required field
      buildCustomerDoc('good'),
    ];

    await syncAfterLogin.call();

    expect(customerLocalDataSource.stored.single.customer.id, 'good');
    expect(logger.warnings, isNotEmpty);
    expect(invalidateCalls, 1);
  });

  test(
    'the aggregate download log reports how many records actually persisted, '
    'not just how many were fetched — so a systemic local-write failure is '
    'visible even if every individual record fails',
    () async {
      // Every document is missing required fields, so all of them fail to
      // parse/save locally despite being successfully fetched from the
      // backend.
      customerApiService.documents = <Map<String, Object?>>[
        <String, Object?>{'id': 'broken-1'},
        <String, Object?>{'id': 'broken-2'},
      ];

      await syncAfterLogin.call();

      final Map<String, Object?>? summary =
          logger.infoContextByMessage['Customers downloaded from backend'];
      expect(summary, isNotNull);
      expect(summary!['fetched'], 2);
      expect(summary['savedLocally'], 0);
      expect(summary['failedToSaveLocally'], 2);
      expect(customerLocalDataSource.stored, isEmpty);
    },
  );

  test(
    'logs local customer/collection counts before and after hydration',
    () async {
      customerApiService.documents = <Map<String, Object?>>[
        buildCustomerDoc('c1'),
      ];

      await syncAfterLogin.call();

      final Map<String, Object?>? started =
          logger.infoContextByMessage['Initial sync after login started'];
      final Map<String, Object?>? finished =
          logger.infoContextByMessage['Initial sync after login finished'];
      expect(started?['localCustomersBeforeHydration'], 0);
      expect(finished?['localCustomersAfterHydration'], 1);
    },
  );
}
