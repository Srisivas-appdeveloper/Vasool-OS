import 'package:equatable/equatable.dart';

final class LoginCredentials extends Equatable {
  const LoginCredentials({required this.identifier, required this.password});

  final String identifier;
  final String password;

  @override
  List<Object?> get props => <Object?>[identifier, password];
}
