/// Lets core/security services (which must not depend on the authentication
/// feature — that would create a layering cycle) ask "who is currently
/// logged in?" without importing it. Mirrors the existing
/// `DelegatingTokenRefreshHandler`/`DelegatingSessionInvalidationHandler`
/// pattern in `core/network/api_client.dart`: a delegate slot defined in
/// core, set by whichever feature owns the real answer.
abstract interface class CurrentUserIdProvider {
  String? get currentUserId;
}

final class DelegatingCurrentUserIdProvider implements CurrentUserIdProvider {
  CurrentUserIdProvider? delegate;

  @override
  String? get currentUserId => delegate?.currentUserId;
}
