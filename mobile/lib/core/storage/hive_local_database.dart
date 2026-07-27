import 'dart:convert';
import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

abstract interface class LocalDatabase {
  Box<Object?> get preferences;

  Box<Object?> get syncQueue;

  Box<Object?> get customers;

  Box<Object?> get collections;

  Box<Object?> get routeOrder;

  Box<Object?> get users;

  Box<Object?> get auditLogs;

  Future<void> close();

  Future<void> initialize();
}

final class HiveLocalDatabase implements LocalDatabase {
  HiveLocalDatabase(this._secureStorage);

  final SecureStorageService _secureStorage;
  Box<Object?>? _preferences;
  Box<Object?>? _syncQueue;
  Box<Object?>? _customers;
  Box<Object?>? _collections;
  Box<Object?>? _routeOrder;
  Box<Object?>? _users;
  Box<Object?>? _auditLogs;

  @override
  Box<Object?> get collections => _requireBox(_collections);

  @override
  Box<Object?> get customers => _requireBox(_customers);

  @override
  Box<Object?> get preferences => _requireBox(_preferences);

  @override
  Box<Object?> get syncQueue => _requireBox(_syncQueue);

  @override
  Box<Object?> get routeOrder => _requireBox(_routeOrder);

  @override
  Box<Object?> get users => _requireBox(_users);

  @override
  Box<Object?> get auditLogs => _requireBox(_auditLogs);

  @override
  Future<void> close() async {
    await _preferences?.close();
    await _syncQueue?.close();
    await _customers?.close();
    await _collections?.close();
    await _routeOrder?.close();
    await _users?.close();
    await _auditLogs?.close();
  }

  @override
  Future<void> initialize() async {
    await Hive.initFlutter();
    final HiveCipher cipher = HiveAesCipher(await _getOrCreateEncryptionKey());

    _preferences = await _openBoxSafely(AppConstants.preferencesBox, cipher);
    _syncQueue = await _openBoxSafely(AppConstants.syncQueueBox, cipher);
    _customers = await _openBoxSafely(AppConstants.customersBox, cipher);
    _collections = await _openBoxSafely(AppConstants.collectionsBox, cipher);
    _routeOrder = await _openBoxSafely(AppConstants.routeOrderBox, cipher);
    _users = await _openBoxSafely(AppConstants.usersBox, cipher);
    _auditLogs = await _openBoxSafely(AppConstants.auditLogsBox, cipher);
  }

  Future<Box<Object?>> _openBoxSafely(String name, HiveCipher cipher) async {
    try {
      return await Hive.openBox<Object?>(name, encryptionCipher: cipher);
    } catch (_) {
      await Hive.deleteBoxFromDisk(name);
      return await Hive.openBox<Object?>(name, encryptionCipher: cipher);
    }
  }

  Future<List<int>> _getOrCreateEncryptionKey() async {
    final String? stored = await _secureStorage.read(
      AppConstants.encryptionKeyName,
    );
    if (stored != null) {
      return base64Url.decode(stored);
    }

    final Random random = Random.secure();
    final List<int> key = List<int>.generate(32, (_) => random.nextInt(256));
    await _secureStorage.write(
      AppConstants.encryptionKeyName,
      base64UrlEncode(key),
    );
    return key;
  }

  Box<Object?> _requireBox(Box<Object?>? box) {
    if (box == null || !box.isOpen) {
      throw StateError('HiveLocalDatabase has not been initialized.');
    }
    return box;
  }
}
