import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_exception.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

String _sha256Of(Object? object) {
  Object? sortJson(Object? obj) {
    if (obj is Map) {
      final List<String> sortedKeys = obj.keys.map((dynamic e) => e.toString()).toList()..sort();
      return <String, Object?>{
        for (final String key in sortedKeys) key: sortJson(obj[key]),
      };
    }
    if (obj is List) {
      return obj.map(sortJson).toList();
    }
    return obj;
  }

  return sha256.convert(utf8.encode(jsonEncode(sortJson(object)))).toString();
}

void main() {
  group('Backup, Restore & Data Recovery Tests', () {
    late _InMemoryBox preferencesBox;
    late _InMemoryBox customersBox;
    late _InMemoryBox collectionsBox;
    late _InMemoryBox syncQueueBox;
    late HiveSettingsLocalDataSource dataSource;

    setUp(() {
      preferencesBox = _InMemoryBox();
      customersBox = _InMemoryBox();
      collectionsBox = _InMemoryBox();
      syncQueueBox = _InMemoryBox();

      dataSource = HiveSettingsLocalDataSource(
        preferencesBox,
        customersBox: customersBox,
        collectionsBox: collectionsBox,
        syncQueueBox: syncQueueBox,
      );
    });

    test('exports complete versioned backup with SHA-256 checksum and all 4 modules', () async {
      await dataSource.saveUserProfile(const UserProfile(
        id: 'u1',
        displayName: 'Test User',
        email: 'test@example.com',
        phone: '9876543210',
        role: 'Collector',
        companyName: 'Vasool Pvt Ltd',
        branch: 'Chennai',
        employeeId: 'EMP1',
      ));
      await customersBox.put('cust_101', '{"id":"cust_101","fullName":"Ramesh"}');
      await collectionsBox.put('col_202', '{"id":"col_202","amount":500}');
      await syncQueueBox.put('job_303', <String, Object?>{'jobId': 'job_303', 'entityType': 'customer'});

      final String backupJson = await dataSource.exportBackupData();
      final Map<String, dynamic> parsed = Map<String, dynamic>.from(jsonDecode(backupJson) as Map);

      expect(parsed.containsKey('metadata'), isTrue);
      expect(parsed.containsKey('data'), isTrue);

      final Map<String, dynamic> metadata = Map<String, dynamic>.from(parsed['metadata'] as Map);
      expect(metadata['version'], equals('1.0'));
      expect(metadata['checksum'], isNotEmpty);

      final Map<String, dynamic> data = Map<String, dynamic>.from(parsed['data'] as Map);
      expect(data.containsKey('preferences'), isTrue);
      expect(data.containsKey('customers'), isTrue);
      expect(data.containsKey('collections'), isTrue);
      expect(data.containsKey('syncQueue'), isTrue);

      expect(metadata['checksum'], equals(_sha256Of(data)));
    });

    test('excludes sensitive credentials from backup output', () async {
      await preferencesBox.put('vasool_os_access_token', 'secret_access_token');
      await preferencesBox.put('vasool_os_mpin', '1234');
      await preferencesBox.put('regular_pref', 'public_value');

      final String backupJson = await dataSource.exportBackupData();
      expect(backupJson.contains('secret_access_token'), isFalse);
      expect(backupJson.contains('1234'), isFalse);
      expect(backupJson.contains('public_value'), isTrue);
    });

    test('restores all modules cleanly into Hive boxes', () async {
      final Map<String, dynamic> data = <String, dynamic>{
        'preferences': <String, dynamic>{
          'user_profile_key': '{"id":"u1","displayName":"Restored User","email":"r@example.com","phone":"999","role":"Collector","companyName":"C","branch":"B","employeeId":"E1"}',
        },
        'customers': <String, dynamic>{
          'c1': '{"id":"c1","fullName":"Restored Customer"}',
        },
        'collections': <String, dynamic>{
          'col1': '{"id":"col1","amount":1000}',
        },
        'syncQueue': <String, dynamic>{
          'job1': <String, dynamic>{'jobId': 'job1', 'entityType': 'collection'},
        },
      };

      final String checksum = _sha256Of(data);

      final Map<String, dynamic> backupPackage = <String, dynamic>{
        'metadata': <String, dynamic>{
          'version': '1.0',
          'checksum': checksum,
        },
        'data': data,
      };

      await dataSource.restoreBackupData(jsonEncode(backupPackage));

      final UserProfile restoredProfile = await dataSource.getUserProfile();
      expect(restoredProfile.displayName, equals('Restored User'));
      expect(customersBox.get('c1'), equals('{"id":"c1","fullName":"Restored Customer"}'));
      expect(collectionsBox.get('col1'), equals('{"id":"col1","amount":1000}'));
      expect(syncQueueBox.get('job1'), isNotNull);
    });

    test('throws InvalidChecksumException if backup data is tampered', () async {
      final Map<String, dynamic> data = <String, dynamic>{
        'preferences': <String, dynamic>{'a': 'b'},
      };

      final Map<String, dynamic> backupPackage = <String, dynamic>{
        'metadata': <String, dynamic>{
          'version': '1.0',
          'checksum': 'bad_fake_checksum_123',
        },
        'data': data,
      };

      expect(
        () => dataSource.restoreBackupData(jsonEncode(backupPackage)),
        throwsA(isA<InvalidChecksumException>()),
      );
    });

    test('throws CorruptBackupException if payload is invalid JSON or missing sections', () async {
      expect(
        () => dataSource.restoreBackupData('{invalid_json: true'),
        throwsA(isA<CorruptBackupException>()),
      );

      expect(
        () => dataSource.restoreBackupData(jsonEncode(<String, dynamic>{'missing_sections': true})),
        throwsA(isA<CorruptBackupException>()),
      );
    });

    test('throws UnsupportedBackupVersionException for incompatible version', () async {
      final Map<String, dynamic> backupPackage = <String, dynamic>{
        'metadata': <String, dynamic>{
          'version': '99.0',
          'checksum': '',
        },
        'data': <String, dynamic>{},
      };

      expect(
        () => dataSource.restoreBackupData(jsonEncode(backupPackage)),
        throwsA(isA<UnsupportedBackupVersionException>()),
      );
    });

    test('performs automatic rollback if restore fails midway', () async {
      await dataSource.saveBusinessProfile(BusinessProfile.defaultProfile.copyWith(
        businessName: 'Original Business',
        gstNumber: 'GST1',
        address: 'Original Addr',
        phone: '000',
        email: 'b@example.com',
        currency: 'INR',
        timeZone: 'IST',
        dateFormat: 'DD/MM/YYYY',
        branches: <String>['Main'],
      ));
      await customersBox.put('c_orig', 'Original Customer Data');

      final _FailingBox failingCollectionsBox = _FailingBox();
      final HiveSettingsLocalDataSource failingDataSource = HiveSettingsLocalDataSource(
        preferencesBox,
        customersBox: customersBox,
        collectionsBox: failingCollectionsBox,
        syncQueueBox: syncQueueBox,
      );

      final Map<String, dynamic> data = <String, dynamic>{
        'collections': <String, dynamic>{'col_fail': 'Fail Collection'},
        'customers': <String, dynamic>{'c_new': 'New Customer'},
        'preferences': <String, dynamic>{
          'business_profile_key': '{"businessName":"New Business","gstNumber":"G2","address":"New Addr","phone":"111","email":"new@ex.com","currency":"INR","timeZone":"IST","dateFormat":"DD/MM/YYYY","branches":["B1"]}',
        },
        'syncQueue': <String, dynamic>{},
      };
      final String checksum = _sha256Of(data);
      final Map<String, dynamic> backupPackage = <String, dynamic>{
        'metadata': <String, dynamic>{'version': '1.0', 'checksum': checksum},
        'data': data,
      };

      await expectLater(
        failingDataSource.restoreBackupData(jsonEncode(backupPackage)),
        throwsA(isA<BackupRestoreFailedException>()),
      );

      // Verify rollback preserved original state
      final BusinessProfile currentBusiness = await dataSource.getBusinessProfile();
      expect(currentBusiness.businessName, equals('Original Business'));
      expect(customersBox.get('c_orig'), equals('Original Customer Data'));
    });
  });
}

final class _InMemoryBox implements Box<Object?> {
  final Map<Object?, Object?> _storage = <Object?, Object?>{};

  @override
  Map<dynamic, dynamic> toMap() => Map<dynamic, dynamic>.from(_storage);

  @override
  Object? get(Object? key, {Object? defaultValue}) => _storage[key] ?? defaultValue;

  @override
  Future<void> put(Object? key, Object? value) async => _storage[key] = value;

  @override
  Future<void> delete(Object? key) async => _storage.remove(key);

  @override
  Future<int> clear() async {
    final int count = _storage.length;
    _storage.clear();
    return count;
  }

  @override
  Iterable<Object?> get keys => _storage.keys;

  @override
  Iterable<Object?> get values => _storage.values;

  @override
  bool get isOpen => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FailingBox implements Box<Object?> {
  final Map<Object?, Object?> _storage = <Object?, Object?>{};

  @override
  Map<dynamic, dynamic> toMap() => Map<dynamic, dynamic>.from(_storage);

  @override
  Object? get(Object? key, {Object? defaultValue}) => _storage[key] ?? defaultValue;

  @override
  Future<void> put(Object? key, Object? value) async {
    if (key == 'col_fail') {
      throw Exception('Simulated Hive Disk Error');
    }
    _storage[key] = value;
  }

  @override
  Future<int> clear() async {
    _storage.clear();
    return 0;
  }

  @override
  Iterable<Object?> get keys => _storage.keys;

  @override
  Iterable<Object?> get values => _storage.values;

  @override
  bool get isOpen => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
