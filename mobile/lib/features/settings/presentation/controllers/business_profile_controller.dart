import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';

final AsyncNotifierProvider<BusinessProfileController, BusinessProfile>
    businessProfileControllerProvider =
    AsyncNotifierProvider<BusinessProfileController, BusinessProfile>(
        BusinessProfileController.new);

class BusinessProfileController extends AsyncNotifier<BusinessProfile> {
  @override
  Future<BusinessProfile> build() async {
    final useCase = ref.watch(getBusinessProfileUseCaseProvider);
    return useCase();
  }

  Future<void> updateBusinessProfile(BusinessProfile updatedProfile) async {
    state = const AsyncValue<BusinessProfile>.loading();
    state = await AsyncValue.guard<BusinessProfile>(() async {
      await ref.read(updateBusinessProfileUseCaseProvider)(updatedProfile);
      ref.read(appInvalidatorProvider).invalidateBusinessProfile();
      return updatedProfile;
    });
  }
}
