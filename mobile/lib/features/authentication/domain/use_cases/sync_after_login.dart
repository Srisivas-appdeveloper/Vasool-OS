import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// Runs right after a successful login/registration to populate the local
/// cache from the backend: the Business Profile and the Users list. Phase 1
/// intentionally does **not** hydrate Customers/Loans/Collections — the
/// backend has no real persistence for those yet (their endpoints stay
/// stubs), so there is nothing there to fetch; that's Phase 2.
///
/// Never throws: a network hiccup right after login must never strand the
/// user or block navigation to the Dashboard. Any pre-existing local cache
/// (from a prior session on this device) remains usable, and hydration can
/// simply be retried later.
final class SyncAfterLogin {
  const SyncAfterLogin({
    required this.settingsRepository,
    required this.businessUserRepository,
    required this.logger,
  });

  final BusinessUserRepository businessUserRepository;
  final AppLogger logger;
  final SettingsRepository settingsRepository;

  Future<void> call() async {
    await _guard('business_profile', settingsRepository.refreshFromBackend);
    await _guard('business_users', businessUserRepository.refreshFromBackend);
  }

  Future<void> _guard(String target, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      logger.warning('Post-login hydration failed', <String, Object?>{
        'target': target,
        'error': error.toString(),
      });
    }
  }
}
