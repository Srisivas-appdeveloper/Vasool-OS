import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_tokens.freezed.dart';
part 'session_tokens.g.dart';

@freezed
abstract class SessionTokens with _$SessionTokens {
  const factory SessionTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
    String? businessId,
  }) = _SessionTokens;

  factory SessionTokens.fromJson(Map<String, Object?> json) =>
      _$SessionTokensFromJson(json);
}
