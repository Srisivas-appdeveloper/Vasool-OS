import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/onboarding/domain/validation/registration_validation.dart';

void main() {
  group('username', () {
    test('rejects empty', () {
      expect(RegistrationValidation.username(''), isNotNull);
      expect(RegistrationValidation.username(null), isNotNull);
    });

    test('rejects fewer than 4 characters', () {
      expect(RegistrationValidation.username('ab1'), isNotNull);
    });

    test('rejects disallowed characters', () {
      expect(RegistrationValidation.username('owner name'), isNotNull);
      expect(RegistrationValidation.username('owner@name'), isNotNull);
    });

    test('accepts a valid username', () {
      expect(RegistrationValidation.username('owner_1.kumar'), isNull);
    });
  });

  group('password', () {
    test('rejects fewer than 8 characters', () {
      expect(RegistrationValidation.password('Ab1!'), isNotNull);
    });

    test('rejects missing uppercase', () {
      expect(RegistrationValidation.password('lowercase1!'), isNotNull);
    });

    test('rejects missing lowercase', () {
      expect(RegistrationValidation.password('UPPERCASE1!'), isNotNull);
    });

    test('rejects missing digit', () {
      expect(RegistrationValidation.password('NoDigitsHere!'), isNotNull);
    });

    test('rejects missing special character', () {
      expect(RegistrationValidation.password('NoSpecial123'), isNotNull);
    });

    test('accepts a password meeting every rule', () {
      expect(RegistrationValidation.password('Sup3r!Secret'), isNull);
    });
  });

  group('confirmPassword', () {
    test('rejects a mismatch', () {
      expect(
        RegistrationValidation.confirmPassword('Sup3r!Secret', 'Different1!'),
        isNotNull,
      );
    });

    test('accepts a match', () {
      expect(
        RegistrationValidation.confirmPassword('Sup3r!Secret', 'Sup3r!Secret'),
        isNull,
      );
    });
  });

  group('mpin', () {
    test('rejects non-4-digit input', () {
      expect(RegistrationValidation.mpin('123'), isNotNull);
      expect(RegistrationValidation.mpin('12345'), isNotNull);
      expect(RegistrationValidation.mpin('12ab'), isNotNull);
    });

    test('accepts a 4-digit PIN', () {
      expect(RegistrationValidation.mpin('4321'), isNull);
    });
  });

  group('confirmMpin', () {
    test('rejects a mismatch', () {
      expect(RegistrationValidation.confirmMpin('4321', '1234'), isNotNull);
    });

    test('accepts a match', () {
      expect(RegistrationValidation.confirmMpin('4321', '4321'), isNull);
    });
  });
}
