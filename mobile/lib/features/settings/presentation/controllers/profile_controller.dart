import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';

final AsyncNotifierProvider<ProfileController, UserProfile>
    profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(
        ProfileController.new);

class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    final useCase = ref.watch(getUserProfileUseCaseProvider);
    return useCase();
  }

  Future<void> updateProfile(UserProfile updatedProfile) async {
    state = const AsyncValue<UserProfile>.loading();
    state = await AsyncValue.guard<UserProfile>(() async {
      await ref.read(updateUserProfileUseCaseProvider)(updatedProfile);
      ref.read(appInvalidatorProvider).invalidateBusinessProfile();
      return updatedProfile;
    });
  }
}
