import 'package:equatable/equatable.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';

sealed class NetworkResult<T> extends Equatable {
  const NetworkResult();

  const factory NetworkResult.success(T data) = NetworkSuccess<T>;
  const factory NetworkResult.failure(NetworkException exception) = NetworkFailure<T>;

  bool get isSuccess => this is NetworkSuccess<T>;
  bool get isFailure => this is NetworkFailure<T>;

  T? get dataOrNull => switch (this) {
    NetworkSuccess<T>(:final data) => data,
    NetworkFailure<T>() => null,
  };

  NetworkException? get exceptionOrNull => switch (this) {
    NetworkSuccess<T>() => null,
    NetworkFailure<T>(:final exception) => exception,
  };

  R when<R>({
    required R Function(T data) success,
    required R Function(NetworkException exception) failure,
  }) => switch (this) {
    NetworkSuccess<T>(:final data) => success(data),
    NetworkFailure<T>(:final exception) => failure(exception),
  };
}

final class NetworkSuccess<T> extends NetworkResult<T> {
  const NetworkSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => <Object?>[data];
}

final class NetworkFailure<T> extends NetworkResult<T> {
  const NetworkFailure(this.exception);

  final NetworkException exception;

  @override
  List<Object?> get props => <Object?>[exception];
}
