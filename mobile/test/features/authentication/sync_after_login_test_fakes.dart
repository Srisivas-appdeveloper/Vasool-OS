import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

Map<String, Object?> buildCustomerDoc(String id, {String name = 'Ramesh Kumar'}) {
  return <String, Object?>{
    'id': id,
    'customerCode': 'CUST-$id',
    'fullName': name,
    'mobileNumber': '9876543210',
    'address': '12 Bazaar St',
    'city': 'Madurai',
    'state': 'TN',
    'pinCode': '625001',
    'status': 'active',
    'notes': '',
    'loan': <String, Object?>{
      'loanAmountMinor': 1000000,
      'interestType': 'flat',
      'interestRateBasisPoints': 1200,
      'startDate': '2026-07-01T00:00:00.000Z',
      'endDate': '2026-12-01T00:00:00.000Z',
      'collectionType': 'daily',
      'collectionAmountMinor': 10000,
      'outstandingAmountMinor': 1000000,
      'totalPaidMinor': 0,
      'balanceMinor': 1000000,
    },
    'createdAt': '2026-07-28T10:00:00.000Z',
    'updatedAt': '2026-07-28T10:00:00.000Z',
    'alternateNumber': null,
    'email': null,
    'aadhaarNumber': null,
    'panNumber': null,
    'photoPath': null,
    'deletedAt': null,
    'collectionLocations': const <Object?>[],
  };
}

Map<String, Object?> buildCollectionDoc(String id, String customerId) {
  return <String, Object?>{
    'id': id,
    'collectionCode': 'COL-$id',
    'customerId': customerId,
    'scheduledDate': '2026-07-28T00:00:00.000Z',
    'dueAmountMinor': 10000,
    'paidAmountMinor': 10000,
    'remainingAmountMinor': 0,
    'status': 'paid',
    'paymentMethod': 'cash',
    'collectorId': 'collector-1',
    'notes': '',
    'syncStatus': 'pending',
    'createdAt': '2026-07-28T10:05:00.000Z',
    'updatedAt': '2026-07-28T10:05:00.000Z',
    'paymentDate': '2026-07-28T10:05:00.000Z',
    'latitude': null,
    'longitude': null,
    'lastSyncError': null,
    'syncAttemptCount': 2,
    'skipReason': null,
  };
}

final class StubSettingsRepository implements SettingsRepository {
  int refreshCalls = 0;

  @override
  Future<void> refreshFromBackend() async => refreshCalls += 1;

  @override
  Future<AboutInfo> getAboutInfo() async => AboutInfo.defaultInfo;

  @override
  Future<BackupInfo> getBackupInfo() async => BackupInfo.defaultInfo;

  @override
  Future<BusinessProfile> getBusinessProfile() async =>
      BusinessProfile.defaultProfile;

  @override
  Future<List<FaqItem>> getFaqItems() async => const <FaqItem>[];

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      NotificationSettings.defaultSettings;

  @override
  Future<SecuritySettings> getSecuritySettings() async =>
      SecuritySettings.defaultSettings;

  @override
  Future<UserProfile> getUserProfile() async => UserProfile.defaultProfile;

  @override
  Future<String> exportLocalBackup() async => '';

  @override
  Future<void> restoreLocalBackup(String jsonPayload) async {}

  @override
  Future<void> updateBusinessProfile(BusinessProfile profile) async {}

  @override
  Future<void> updateNotificationSettings(
    NotificationSettings settings,
  ) async {}

  @override
  Future<void> updateSecuritySettings(SecuritySettings settings) async {}

  @override
  Future<void> updateUserProfile(UserProfile profile) async {}
}

final class StubBusinessUserRepository implements BusinessUserRepository {
  int refreshCalls = 0;

  @override
  Future<void> refreshFromBackend() async => refreshCalls += 1;

  @override
  Future<BusinessUser?> findByUsername(String username) async => null;

  @override
  Future<BusinessUser?> getUser(String userId) async => null;

  @override
  Future<BusinessUserPage> getUsers(BusinessUserQuery query) async =>
      BusinessUserPage(
        items: const <BusinessUser>[],
        total: 0,
        page: query.page,
        pageSize: query.pageSize,
      );

  @override
  Future<bool> isUsernameTaken(
    String username, {
    String? excludingUserId,
  }) async =>
      false;

  @override
  Future<BusinessUser> createUser({
    required String fullName,
    required String username,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
  }) => throw UnimplementedError();

  @override
  Future<BusinessUser> updateUser(BusinessUser user) =>
      throw UnimplementedError();

  @override
  Future<void> resetPassword({
    required String userId,
    required String newPassword,
  }) async {}
}

final class FakeCustomerApiService implements CustomerApiService {
  List<Map<String, Object?>> documents = <Map<String, Object?>>[];
  Object? failure;

  @override
  Future<List<Map<String, Object?>>> getCustomers({
    int page = 1,
    int pageSize = 100,
    String? search,
  }) async {
    final Object? error = failure;
    if (error != null) {
      throw error;
    }
    return page == 1 ? documents : <Map<String, Object?>>[];
  }

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) async => null;

  @override
  Future<Map<String, Object?>> createCustomer(
    Map<String, Object?> payload,
  ) async =>
      <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateCustomer(
    String id,
    Map<String, Object?> payload,
  ) async =>
      <String, Object?>{};

  @override
  Future<void> deleteCustomer(String id) async {}

  @override
  Future<void> archiveCustomer(String id) async {}

  @override
  Future<void> cascadeDeleteCustomer(String id) async {}

  @override
  Future<Map<String, Object?>> restoreCustomer(String id) async =>
      <String, Object?>{};
}

final class FakeCollectionApiService implements CollectionApiService {
  List<Map<String, Object?>> documents = <Map<String, Object?>>[];
  Object? failure;

  @override
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  }) async {
    final Object? error = failure;
    if (error != null) {
      throw error;
    }
    return page == 1 ? documents : <Map<String, Object?>>[];
  }

  @override
  Future<Map<String, Object?>?> getCollectionById(String id) async => null;

  @override
  Future<Map<String, Object?>> createCollection(
    Map<String, Object?> payload,
  ) async =>
      <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  ) async =>
      <String, Object?>{};

  @override
  Future<Map<String, Object?>> recordPayment(
    String collectionId,
    Map<String, Object?> payload,
  ) async =>
      <String, Object?>{};

  @override
  Future<void> deleteCollection(String id) async {}
}

final class FakeCustomerLocalDataSource implements CustomerLocalDataSource {
  final List<CustomerModel> stored = <CustomerModel>[];

  @override
  Future<void> put(CustomerModel customer) async => stored.add(customer);

  @override
  Future<List<CustomerModel>> getAll() async => stored;

  @override
  Future<CustomerModel?> getById(String customerId) async => null;

  @override
  Future<void> delete(String customerId) async {
    stored.removeWhere((item) => item.customer.id == customerId);
  }
}

final class FakeCollectionLocalDataSource implements CollectionLocalDataSource {
  final List<CollectionModel> stored = <CollectionModel>[];

  @override
  Future<void> put(CollectionModel collection) async => stored.add(collection);

  @override
  Future<List<CollectionModel>> getAll() async => stored;

  @override
  Future<CollectionModel?> getById(String collectionId) async => null;

  @override
  Future<void> delete(String collectionId) async {
    stored.removeWhere(
      (CollectionModel model) => model.collection.id == collectionId,
    );
  }
}

final class RecordingLogger implements AppLogger {
  final List<String> warnings = <String>[];
  final Map<String, Map<String, Object?>> infoContextByMessage =
      <String, Map<String, Object?>>{};

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {
    infoContextByMessage[message] = context;
  }

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {
    warnings.add(message);
  }
}
