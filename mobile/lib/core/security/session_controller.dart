import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/session_tokens.dart';

final AsyncNotifierProvider<SessionController, SessionTokens?>
sessionControllerProvider =
    AsyncNotifierProvider<SessionController, SessionTokens?>(
      SessionController.new,
    );

final class SessionController extends AsyncNotifier<SessionTokens?> {
  @override
  Future<SessionTokens?> build() =>
      ref.watch(authenticationServiceProvider).restoreSession();

  Future<void> accept(SessionTokens session) async {
    state = const AsyncLoading<SessionTokens?>();
    state = await AsyncValue.guard<SessionTokens?>(() async {
      await ref.read(authenticationServiceProvider).saveSession(session);
      return session;
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading<SessionTokens?>();
    state = await AsyncValue.guard<SessionTokens?>(() async {
      await ref.read(authenticationServiceProvider).clearSession();
      return null;
    });
  }
}
