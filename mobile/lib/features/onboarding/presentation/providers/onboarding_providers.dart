import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/features/users/presentation/providers/business_user_providers.dart';

final Provider<RegisterBusiness> registerBusinessProvider =
    Provider<RegisterBusiness>(
      (Ref ref) => RegisterBusiness(
        settings: ref.watch(settingsRepositoryProvider),
        createUser: ref.watch(createUserProvider),
        appMetadata: ref.watch(appMetadataServiceProvider),
        uuid: ref.watch(customerUuidGeneratorProvider),
      ),
    );
