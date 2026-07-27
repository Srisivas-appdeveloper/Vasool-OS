import 'dart:async';

import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_engine.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/data/datasources/business_user_local_data_source.dart';
import 'package:vasool_os/features/users/data/models/business_user_model.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

final class BusinessUserRepositoryImpl implements BusinessUserRepository {
  factory BusinessUserRepositoryImpl({
    required BusinessUserLocalDataSource local,
    required AppLogger logger,
    required UuidGenerator uuidGenerator,
    SyncQueue? syncQueue,
    SyncEngine? syncEngine,
    DateTime Function()? clock,
  }) => BusinessUserRepositoryImpl._(
    local,
    logger,
    uuidGenerator,
    syncQueue,
    syncEngine,
    clock ?? DateTime.now,
  );

  BusinessUserRepositoryImpl._(
    this._local,
    this._logger,
    this._uuidGenerator,
    this._syncQueue,
    this._syncEngine,
    this._clock,
  );

  final DateTime Function() _clock;
  final BusinessUserLocalDataSource _local;
  final AppLogger _logger;
  final SyncEngine? _syncEngine;
  final SyncQueue? _syncQueue;
  final UuidGenerator _uuidGenerator;

  @override
  Future<BusinessUser?> findByUsername(String username) async {
    final String normalized = _normalize(username);
    final List<BusinessUser> all = await _allUsers();
    for (final BusinessUser user in all) {
      if (_normalize(user.username) == normalized) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<BusinessUser?> getUser(String userId) async {
    try {
      final BusinessUserModel? model = await _local.getById(userId);
      return model?.toDomain();
    } on Object catch (error, stackTrace) {
      throw _storageFailure('User fetch failed', error, stackTrace);
    }
  }

  @override
  Future<BusinessUserPage> getUsers(BusinessUserQuery query) async {
    try {
      final List<BusinessUser> all = await _allUsers();

      final String search = _normalize(query.searchTerm);
      final List<BusinessUser> matches = all.where((BusinessUser user) {
        final BusinessUserFilter filter = query.filter;
        if (filter.roles.isNotEmpty && !filter.roles.contains(user.role)) {
          return false;
        }
        if (filter.statuses.isNotEmpty &&
            !filter.statuses.contains(user.status)) {
          return false;
        }
        return _matchesSearch(user, search);
      }).toList(growable: false);

      final int start = (query.page - 1) * query.pageSize;
      if (start >= matches.length && matches.isNotEmpty) {
        return BusinessUserPage(
          items: const <BusinessUser>[],
          total: matches.length,
          page: query.page,
          pageSize: query.pageSize,
        );
      }

      final List<BusinessUser> items = matches.isEmpty
          ? const <BusinessUser>[]
          : matches.skip(start).take(query.pageSize).toList(growable: false);

      return BusinessUserPage(
        items: items,
        total: matches.length,
        page: query.page,
        pageSize: query.pageSize,
      );
    } on Object catch (error, stackTrace) {
      throw _storageFailure('User list failed', error, stackTrace);
    }
  }

  @override
  Future<bool> isUsernameTaken(
    String username, {
    String? excludingUserId,
  }) async {
    final BusinessUser? existing = await findByUsername(username);
    if (existing == null) {
      return false;
    }
    return existing.id != excludingUserId;
  }

  @override
  Future<BusinessUser> saveUser(BusinessUser user) async {
    try {
      final BusinessUserModel? existing = await _local.getById(user.id);
      final DateTime now = _clock().toUtc();
      final BusinessUser normalized = user.copyWith(
        fullName: user.fullName.trim(),
        username: user.username.trim(),
        phone: user.phone.trim(),
        email: _nullableTrim(user.email),
        updatedAt: now,
      );
      await _local.put(BusinessUserModel.fromDomain(normalized));
      await _enqueue(
        normalized,
        existing == null ? SyncOperation.create : SyncOperation.update,
      );
      _logger.info('Business user saved locally', <String, Object?>{
        'entityType': 'business_user',
        'operation': existing == null ? 'create' : 'update',
      });
      _triggerSyncIfOnline();
      return normalized;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('User save failed', error, stackTrace);
    }
  }

  Future<List<BusinessUser>> _allUsers() async =>
      (await _local.getAll())
          .map((BusinessUserModel model) => model.toDomain())
          .toList(growable: false);

  Future<void> _enqueue(BusinessUser user, SyncOperation operation) async {
    final SyncQueue? queue = _syncQueue;
    if (queue != null) {
      await queue.enqueue(
        SyncJob(
          jobId: _uuidGenerator.generate(),
          entityType: 'business_user',
          entityId: user.id,
          operation: operation,
          payload: user.toJson(),
          priority: SyncPriority.medium,
          createdAt: _clock().toUtc(),
        ),
      );
    }
  }

  void _triggerSyncIfOnline() {
    final SyncEngine? engine = _syncEngine;
    if (engine != null) {
      unawaited(engine.syncNow());
    }
  }

  bool _matchesSearch(BusinessUser user, String search) {
    if (search.isEmpty) {
      return true;
    }
    return <String>[
      user.fullName,
      user.username,
      user.phone,
      user.email ?? '',
    ].any((String value) => _normalize(value).contains(search));
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String? _nullableTrim(String? value) {
    final String normalized = value?.trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }

  BusinessUserFailure _storageFailure(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    _logger.error(message, error: error, stackTrace: stackTrace);
    return BusinessUserFailure(
      BusinessUserFailureType.storage,
      technicalMessage: error.runtimeType.toString(),
    );
  }
}
