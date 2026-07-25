import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/network/network_result.dart';

void main() {
  group('NetworkException', () {
    test('NoInternetException has default message', () {
      const exception = NoInternetException();
      expect(exception.message, contains('No internet connection'));
      expect(exception.statusCode, isNull);
    });

    test('UnauthorizedException contains status 401', () {
      const exception = UnauthorizedException();
      expect(exception.statusCode, equals(401));
    });

    test('ValidationException holds field errors', () {
      const exception = ValidationException(
        message: 'Invalid data',
        fieldErrors: <String, String>{'email': 'Invalid format'},
      );
      expect(exception.fieldErrors['email'], equals('Invalid format'));
      expect(exception.statusCode, equals(422));
    });
  });

  group('NetworkResult', () {
    test('NetworkSuccess pattern matching works', () {
      const NetworkResult<String> result = NetworkResult<String>.success('data');
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, equals('data'));
      expect(result.exceptionOrNull, isNull);

      final val = result.when(
        success: (d) => 'Success: $d',
        failure: (e) => 'Failure',
      );
      expect(val, equals('Success: data'));
    });

    test('NetworkFailure pattern matching works', () {
      const NetworkResult<String> result = NetworkResult<String>.failure(
        NoInternetException(),
      );
      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.exceptionOrNull, isA<NoInternetException>());

      final val = result.when(
        success: (d) => 'Success',
        failure: (e) => 'Failure: ${e.message}',
      );
      expect(val, contains('Failure: No internet connection'));
    });
  });
}
