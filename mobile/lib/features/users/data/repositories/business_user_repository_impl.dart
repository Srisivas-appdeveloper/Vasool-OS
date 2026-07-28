// ignore_for_file: prefer_initializing_formals
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/api/business_user_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/users/data/datasources/business_user_local_data_source.dart';
import 'package:vasool_os/features/users/data/models/business_user_model.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// See [BusinessUserRepository] for why this is backend-first rather than
/// the local-first + optional-sync-queue pattern `CustomerRepositoryImpl`/
/// `CollectionRepositoryImpl` use.
final class BusinessUserRepositoryImpl implements BusinessUserRepository {
  const BusinessUserRepositoryImpl({
    required BusinessUserLocalDataSource local,
    required BusinessUserApiService api,
    required AppLogger logger,
  }) : _local = local,
       _api = api,
       _logger = logger;

  final BusinessUserApiService _api;
  final BusinessUserLocalDataSource _local;
  final AppLogger _logger;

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
  Future<BusinessUser> createUser({
    required String fullName,
    required String username,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
  }) async {
    try {
      final Map<String, Object?> response = await _api.createUser(
        <String, Object?>{
          'full_name': fullName.trim(),
          'username': username.trim(),
          'phone': phone.trim(),
          'password': password,
          'role': role.name,
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        },
      );
      final BusinessUser created = BusinessUser.fromJson(response);
      await _local.put(BusinessUserModel.fromDomain(created));
      _logger.info('Business user created on backend', <String, Object?>{
        'entityType': 'business_user',
        'operation': 'create',
      });
      return created;
    } on ConflictException catch (error) {
      _logger.warning('Username conflict creating business user', <String, Object?>{
        'error': error.message,
      });
      throw BusinessUserFailure(
        BusinessUserFailureType.usernameTaken,
        technicalMessage: error.technicalMessage,
      );
    } on NetworkException catch (error, stackTrace) {
      throw _networkFailure('User creation failed', error, stackTrace);
    }
  }

  @override
  Future<BusinessUser> updateUser(BusinessUser user) async {
    try {
      final BusinessUser normalized = user.copyWith(
        fullName: user.fullName.trim(),
        phone: user.phone.trim(),
        email: _nullableTrim(user.email),
      );
      final Map<String, Object?> response = await _api.updateUser(
        normalized.id,
        <String, Object?>{
          'full_name': normalized.fullName,
          'phone': normalized.phone,
          'email': normalized.email,
          'role': normalized.role.name,
          'status': normalized.status.name,
        },
      );
      final BusinessUser saved = BusinessUser.fromJson(response);
      await _local.put(BusinessUserModel.fromDomain(saved));
      _logger.info('Business user updated on backend', <String, Object?>{
        'entityType': 'business_user',
        'operation': 'update',
      });
      return saved;
    } on NotFoundException catch (error) {
      _logger.warning('Business user not found on backend', <String, Object?>{
        'error': error.message,
      });
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    } on NetworkException catch (error, stackTrace) {
      throw _networkFailure('User update failed', error, stackTrace);
    }
  }

  @override
  Future<void> resetPassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      await _api.resetPassword(userId, <String, Object?>{
        'new_password': newPassword,
      });
      _logger.info('Business user password reset on backend', <String, Object?>{
        'entityType': 'business_user',
        'operation': 'reset_password',
      });
    } on NotFoundException catch (error) {
      _logger.warning('Business user not found on backend', <String, Object?>{
        'error': error.message,
      });
      throw const BusinessUserFailure(BusinessUserFailureType.notFound);
    } on NetworkException catch (error, stackTrace) {
      throw _networkFailure('Password reset failed', error, stackTrace);
    }
  }

  @override
  Future<void> refreshFromBackend() async {
    try {
      final List<Map<String, Object?>> users = await _api.getUsers();
      for (final Map<String, Object?> json in users) {
        await _local.put(BusinessUserModel.fromDomain(BusinessUser.fromJson(json)));
      }
      _logger.info('Business user cache refreshed from backend', <String, Object?>{
        'entityType': 'business_user',
        'operation': 'refresh',
        'count': users.length,
      });
    } on NetworkException catch (error, stackTrace) {
      throw _networkFailure('User list refresh failed', error, stackTrace);
    }
  }

  Future<List<BusinessUser>> _allUsers() async =>
      (await _local.getAll())
          .map((BusinessUserModel model) => model.toDomain())
          .toList(growable: false);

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

  BusinessUserFailure _networkFailure(
    String message,
    NetworkException error,
    StackTrace stackTrace,
  ) {
    _logger.error(message, error: error, stackTrace: stackTrace);
    return BusinessUserFailure(
      BusinessUserFailureType.network,
      technicalMessage: error.message,
    );
  }
}
