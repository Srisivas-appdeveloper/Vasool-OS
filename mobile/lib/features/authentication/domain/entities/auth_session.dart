import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';

part 'auth_session.freezed.dart';

@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({
    required AuthUser user,
    required SessionTokens tokens,
  }) = _AuthSession;
}
