import 'package:equatable/equatable.dart';

enum AuthFailureType {
  invalidCredentials,
  sessionExpired,
  network,
  server,
  malformedResponse,
  storage,
  unknown,
}

final class AuthFailure extends Equatable implements Exception {
  const AuthFailure(this.type, {this.technicalMessage});

  final AuthFailureType type;
  final String? technicalMessage;

  @override
  List<Object?> get props => <Object?>[type, technicalMessage];

  @override
  String toString() => 'AuthFailure($type, $technicalMessage)';
}
