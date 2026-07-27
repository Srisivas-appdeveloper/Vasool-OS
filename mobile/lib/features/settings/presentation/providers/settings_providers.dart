import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:vasool_os/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/settings/domain/usecases/settings_usecases.dart';

final Provider<SettingsLocalDataSource> settingsLocalDataSourceProvider =
    Provider<SettingsLocalDataSource>((Ref ref) {
  final localDb = ref.watch(localDatabaseProvider);
  return HiveSettingsLocalDataSource(
    localDb.preferences,
    customersBox: localDb.customers,
    collectionsBox: localDb.collections,
    syncQueueBox: localDb.syncQueue,
  );
});

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) {
  final dataSource = ref.watch(settingsLocalDataSourceProvider);
  return SettingsRepositoryImpl(
    dataSource,
    apiService: ref.watch(settingsApiServiceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    appConfig: ref.watch(appConfigProvider),
  );
});

// Usecase Providers
final Provider<GetUserProfileUseCase> getUserProfileUseCaseProvider =
    Provider<GetUserProfileUseCase>(
        (Ref ref) => GetUserProfileUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<UpdateUserProfileUseCase> updateUserProfileUseCaseProvider =
    Provider<UpdateUserProfileUseCase>((Ref ref) =>
        UpdateUserProfileUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<GetBusinessProfileUseCase> getBusinessProfileUseCaseProvider =
    Provider<GetBusinessProfileUseCase>((Ref ref) =>
        GetBusinessProfileUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<UpdateBusinessProfileUseCase> updateBusinessProfileUseCaseProvider =
    Provider<UpdateBusinessProfileUseCase>((Ref ref) =>
        UpdateBusinessProfileUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<GetNotificationSettingsUseCase>
    getNotificationSettingsUseCaseProvider =
    Provider<GetNotificationSettingsUseCase>((Ref ref) =>
        GetNotificationSettingsUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<UpdateNotificationSettingsUseCase>
    updateNotificationSettingsUseCaseProvider =
    Provider<UpdateNotificationSettingsUseCase>((Ref ref) =>
        UpdateNotificationSettingsUseCase(
            ref.watch(settingsRepositoryProvider)));

final Provider<GetSecuritySettingsUseCase> getSecuritySettingsUseCaseProvider =
    Provider<GetSecuritySettingsUseCase>((Ref ref) =>
        GetSecuritySettingsUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<UpdateSecuritySettingsUseCase>
    updateSecuritySettingsUseCaseProvider =
    Provider<UpdateSecuritySettingsUseCase>((Ref ref) =>
        UpdateSecuritySettingsUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<GetBackupInfoUseCase> getBackupInfoUseCaseProvider =
    Provider<GetBackupInfoUseCase>(
        (Ref ref) => GetBackupInfoUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<PerformLocalBackupUseCase> performLocalBackupUseCaseProvider =
    Provider<PerformLocalBackupUseCase>((Ref ref) =>
        PerformLocalBackupUseCase(ref.watch(settingsRepositoryProvider)));

final Provider<RestoreLocalBackupUseCase> restoreLocalBackupUseCaseProvider =
    Provider<RestoreLocalBackupUseCase>((Ref ref) =>
        RestoreLocalBackupUseCase(ref.watch(settingsRepositoryProvider)));

final FutureProvider<AboutInfo> aboutInfoProvider = FutureProvider<AboutInfo>(
    (Ref ref) => ref.watch(settingsRepositoryProvider).getAboutInfo());

final FutureProvider<List<FaqItem>> faqItemsProvider =
    FutureProvider<List<FaqItem>>(
        (Ref ref) => ref.watch(settingsRepositoryProvider).getFaqItems());
