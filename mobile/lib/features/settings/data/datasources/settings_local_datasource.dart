import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/features/settings/data/models/backup_info_model.dart';
import 'package:vasool_os/features/settings/data/models/business_profile_model.dart';
import 'package:vasool_os/features/settings/data/models/notification_settings_model.dart';
import 'package:vasool_os/features/settings/data/models/security_settings_model.dart';
import 'package:vasool_os/features/settings/data/models/user_profile_model.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_exception.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

abstract interface class SettingsLocalDataSource {
  Future<UserProfile> getUserProfile();

  Future<void> saveUserProfile(UserProfile profile);

  Future<BusinessProfile> getBusinessProfile();

  Future<void> saveBusinessProfile(BusinessProfile profile);

  Future<NotificationSettings> getNotificationSettings();

  Future<void> saveNotificationSettings(NotificationSettings settings);

  Future<SecuritySettings> getSecuritySettings();

  Future<void> saveSecuritySettings(SecuritySettings settings);

  Future<BackupInfo> getBackupInfo();

  Future<void> saveBackupInfo(BackupInfo info);

  Future<String> exportBackupData();

  Future<void> restoreBackupData(String jsonPayload);

  Future<AboutInfo> getAboutInfo();

  Future<List<FaqItem>> getFaqItems();
}

class HiveSettingsLocalDataSource implements SettingsLocalDataSource {
  HiveSettingsLocalDataSource(
    this._preferencesBox, {
    Box<Object?>? customersBox,
    Box<Object?>? collectionsBox,
    Box<Object?>? syncQueueBox,
  })  : _customersBox = customersBox,
        _collectionsBox = collectionsBox,
        _syncQueueBox = syncQueueBox;

  final Box<Object?> _preferencesBox;
  final Box<Object?>? _customersBox;
  final Box<Object?>? _collectionsBox;
  final Box<Object?>? _syncQueueBox;

  static const String _userProfileKey = 'user_profile_key';
  static const String _businessProfileKey = 'business_profile_key';
  static const String _notificationSettingsKey = 'notification_settings_key';
  static const String _securitySettingsKey = 'security_settings_key';
  static const String _backupInfoKey = 'backup_info_key';

  static const List<String> _sensitiveKeys = <String>[
    'vasool_os_access_token',
    'vasool_os_refresh_token',
    'vasool_os_mpin',
    'vasool_os_encryption_key',
    'vasool_os_password',
  ];

  @override
  Future<UserProfile> getUserProfile() async {
    final Object? raw = _preferencesBox.get(_userProfileKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>);
        return UserProfileModel.fromJson(json);
      } catch (_) {
        return UserProfile.defaultProfile;
      }
    }
    return UserProfile.defaultProfile;
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    final UserProfileModel model = UserProfileModel.fromEntity(profile);
    await _preferencesBox.put(_userProfileKey, jsonEncode(model.toJson()));
  }

  @override
  Future<BusinessProfile> getBusinessProfile() async {
    final Object? raw = _preferencesBox.get(_businessProfileKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>);
        return BusinessProfileModel.fromJson(json);
      } catch (_) {
        return BusinessProfile.defaultProfile;
      }
    }
    return BusinessProfile.defaultProfile;
  }

  @override
  Future<void> saveBusinessProfile(BusinessProfile profile) async {
    final BusinessProfileModel model = BusinessProfileModel.fromEntity(profile);
    await _preferencesBox.put(_businessProfileKey, jsonEncode(model.toJson()));
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async {
    final Object? raw = _preferencesBox.get(_notificationSettingsKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>);
        return NotificationSettingsModel.fromJson(json);
      } catch (_) {
        return NotificationSettings.defaultSettings;
      }
    }
    return NotificationSettings.defaultSettings;
  }

  @override
  Future<void> saveNotificationSettings(NotificationSettings settings) async {
    final NotificationSettingsModel model =
        NotificationSettingsModel.fromEntity(settings);
    await _preferencesBox.put(
      _notificationSettingsKey,
      jsonEncode(model.toJson()),
    );
  }

  @override
  Future<SecuritySettings> getSecuritySettings() async {
    final Object? raw = _preferencesBox.get(_securitySettingsKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>);
        return SecuritySettingsModel.fromJson(json);
      } catch (_) {
        return SecuritySettings.defaultSettings;
      }
    }
    return SecuritySettings.defaultSettings;
  }

  @override
  Future<void> saveSecuritySettings(SecuritySettings settings) async {
    final SecuritySettingsModel model =
        SecuritySettingsModel.fromEntity(settings);
    await _preferencesBox.put(
      _securitySettingsKey,
      jsonEncode(model.toJson()),
    );
  }

  @override
  Future<BackupInfo> getBackupInfo() async {
    final Object? raw = _preferencesBox.get(_backupInfoKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>);
        return BackupInfoModel.fromJson(json);
      } catch (_) {
        return BackupInfo.defaultInfo;
      }
    }
    return BackupInfo.defaultInfo;
  }

  @override
  Future<void> saveBackupInfo(BackupInfo info) async {
    final BackupInfoModel model = BackupInfoModel.fromEntity(info);
    await _preferencesBox.put(_backupInfoKey, jsonEncode(model.toJson()));
  }

  @override
  Future<String> exportBackupData() async {
    final Map<String, dynamic> preferencesMap = <String, dynamic>{};
    for (final Object? key in _preferencesBox.keys) {
      final String keyStr = key.toString();
      if (!_sensitiveKeys.contains(keyStr)) {
        preferencesMap[keyStr] = _preferencesBox.get(key);
      }
    }

    final Map<String, dynamic> customersMap = <String, dynamic>{};
    if (_customersBox != null) {
      for (final Object? key in _customersBox.keys) {
        customersMap[key.toString()] = _customersBox.get(key);
      }
    }

    final Map<String, dynamic> collectionsMap = <String, dynamic>{};
    if (_collectionsBox != null) {
      for (final Object? key in _collectionsBox.keys) {
        collectionsMap[key.toString()] = _collectionsBox.get(key);
      }
    }

    final Map<String, dynamic> syncQueueMap = <String, dynamic>{};
    if (_syncQueueBox != null) {
      for (final Object? key in _syncQueueBox.keys) {
        syncQueueMap[key.toString()] = _syncQueueBox.get(key);
      }
    }

    final Map<String, dynamic> dataSection = <String, dynamic>{
      'collections': collectionsMap,
      'customers': customersMap,
      'preferences': preferencesMap,
      'syncQueue': syncQueueMap,
    };

    final String dataJsonStr = _canonicalJson(dataSection);
    final String checksum = sha256.convert(utf8.encode(dataJsonStr)).toString();

    final Map<String, dynamic> backupPackage = <String, dynamic>{
      'metadata': <String, dynamic>{
        'version': '1.0',
        'appVersion': '1.0.0+1',
        'databaseVersion': 1,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'checksum': checksum,
        'deviceInfo': 'Vasool OS Client',
      },
      'data': dataSection,
    };

    final String fullPayload = jsonEncode(backupPackage);

    final BackupInfo updatedInfo = BackupInfo(
      lastLocalBackupDate: DateTime.now(),
      lastCloudBackupDate: null,
      backupSizeKb: fullPayload.length ~/ 1024 + 1,
      autoBackupEnabled: true,
    );
    await saveBackupInfo(updatedInfo);

    return fullPayload;
  }

  @override
  Future<void> restoreBackupData(String jsonPayload) async {
    Map<String, dynamic> decoded;
    try {
      final Object? parsed = jsonDecode(jsonPayload);
      if (parsed is! Map<dynamic, dynamic>) {
        throw const CorruptBackupException('Backup file content is not a valid JSON object.');
      }
      decoded = Map<String, dynamic>.from(parsed);
    } catch (e) {
      if (e is BackupException) rethrow;
      throw CorruptBackupException('Failed to parse backup JSON: $e');
    }

    if (!decoded.containsKey('metadata') || !decoded.containsKey('data')) {
      throw const CorruptBackupException('Backup payload is missing metadata or data section.');
    }

    final Map<String, dynamic> metadata =
        Map<String, dynamic>.from(decoded['metadata'] as Map<dynamic, dynamic>);
    final Map<String, dynamic> data =
        Map<String, dynamic>.from(decoded['data'] as Map<dynamic, dynamic>);

    final String? version = metadata['version'] as String?;
    if (version == null || !version.startsWith('1.')) {
      throw UnsupportedBackupVersionException(
        'Backup version "$version" is incompatible with this app version.',
      );
    }

    final String? expectedChecksum = metadata['checksum'] as String?;
    if (expectedChecksum != null && expectedChecksum.isNotEmpty) {
      final String dataJsonStr = _canonicalJson(data);
      final String actualChecksum =
          sha256.convert(utf8.encode(dataJsonStr)).toString();
      if (actualChecksum != expectedChecksum) {
        throw const InvalidChecksumException();
      }
    }

    // Safety Snapshot
    final Map<Object?, Object?> oldPreferences = Map<Object?, Object?>.from(_preferencesBox.toMap());
    final Map<Object?, Object?> oldCustomers =
        _customersBox != null ? Map<Object?, Object?>.from(_customersBox.toMap()) : <Object?, Object?>{};
    final Map<Object?, Object?> oldCollections =
        _collectionsBox != null ? Map<Object?, Object?>.from(_collectionsBox.toMap()) : <Object?, Object?>{};
    final Map<Object?, Object?> oldSyncQueue =
        _syncQueueBox != null ? Map<Object?, Object?>.from(_syncQueueBox.toMap()) : <Object?, Object?>{};

    try {
      await _preferencesBox.clear();
      await _customersBox?.clear();
      await _collectionsBox?.clear();
      await _syncQueueBox?.clear();

      final Map<String, dynamic> preferencesMap =
          Map<String, dynamic>.from(data['preferences'] as Map<dynamic, dynamic>? ?? <String, dynamic>{});
      for (final MapEntry<String, dynamic> entry in preferencesMap.entries) {
        if (!_sensitiveKeys.contains(entry.key)) {
          await _preferencesBox.put(entry.key, entry.value);
        }
      }

      final Box<Object?>? cBox = _customersBox;
      if (cBox != null && data.containsKey('customers')) {
        final Map<String, dynamic> customersMap =
            Map<String, dynamic>.from(data['customers'] as Map<dynamic, dynamic>? ?? <String, dynamic>{});
        for (final MapEntry<String, dynamic> entry in customersMap.entries) {
          await cBox.put(entry.key, entry.value);
        }
      }

      final Box<Object?>? colBox = _collectionsBox;
      if (colBox != null && data.containsKey('collections')) {
        final Map<String, dynamic> collectionsMap =
            Map<String, dynamic>.from(data['collections'] as Map<dynamic, dynamic>? ?? <String, dynamic>{});
        for (final MapEntry<String, dynamic> entry in collectionsMap.entries) {
          await colBox.put(entry.key, entry.value);
        }
      }

      final Box<Object?>? sqBox = _syncQueueBox;
      if (sqBox != null && data.containsKey('syncQueue')) {
        final Map<String, dynamic> syncQueueMap =
            Map<String, dynamic>.from(data['syncQueue'] as Map<dynamic, dynamic>? ?? <String, dynamic>{});
        for (final MapEntry<String, dynamic> entry in syncQueueMap.entries) {
          await sqBox.put(entry.key, entry.value);
        }
      }
    } catch (error) {
      // ROLLBACK
      await _preferencesBox.clear();
      for (final MapEntry<Object?, Object?> entry in oldPreferences.entries) {
        await _preferencesBox.put(entry.key, entry.value);
      }
      final Box<Object?>? cBox = _customersBox;
      if (cBox != null) {
        await cBox.clear();
        for (final MapEntry<Object?, Object?> entry in oldCustomers.entries) {
          await cBox.put(entry.key, entry.value);
        }
      }
      final Box<Object?>? colBox = _collectionsBox;
      if (colBox != null) {
        await colBox.clear();
        for (final MapEntry<Object?, Object?> entry in oldCollections.entries) {
          await colBox.put(entry.key, entry.value);
        }
      }
      final Box<Object?>? sqBox = _syncQueueBox;
      if (sqBox != null) {
        await sqBox.clear();
        for (final MapEntry<Object?, Object?> entry in oldSyncQueue.entries) {
          await sqBox.put(entry.key, entry.value);
        }
      }
      throw BackupRestoreFailedException('Restore failed and database was safely rolled back: $error');
    }
  }

  @override
  Future<AboutInfo> getAboutInfo() async {
    return AboutInfo.defaultInfo;
  }

  @override
  Future<List<FaqItem>> getFaqItems() async {
    return const <FaqItem>[
      FaqItem(
        question: 'Does Vasool OS work completely offline?',
        answer:
            'Yes! All collection entries, customer updates, and preference settings are stored locally on your device using encrypted Hive storage.',
        category: 'General',
      ),
      FaqItem(
        question: 'How do I change the app theme or language?',
        answer:
            'Navigate to Settings > App Preferences to switch between Light, Dark, or System Theme, and choose between English and Tamil.',
        category: 'Preferences',
      ),
      FaqItem(
        question: 'How are my field collections backed up?',
        answer:
            'You can generate a full local backup JSON file anytime in Settings > Backup & Restore. Cloud synchronization will be released in an upcoming update.',
        category: 'Data & Backup',
      ),
      FaqItem(
        question: 'What happens if I change my device or log out?',
        answer:
            'Your authentication tokens will be securely removed. Local offline databases remain safely on your device until cleared manually.',
        category: 'Security',
      ),
    ];
  }

  String _canonicalJson(Object? object) {
    return jsonEncode(_sortJson(object));
  }

  Object? _sortJson(Object? object) {
    if (object is Map) {
      final List<String> sortedKeys = object.keys.map((dynamic e) => e.toString()).toList()..sort();
      return <String, Object?>{
        for (final String key in sortedKeys) key: _sortJson(object[key]),
      };
    }
    if (object is List) {
      return object.map(_sortJson).toList();
    }
    return object;
  }
}
