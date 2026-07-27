abstract final class RegistrationValidation {
  static String? businessName(String? value) =>
      (value ?? '').trim().isEmpty ? 'Business name is required' : null;

  static String? fullName(String? value) =>
      (value ?? '').trim().isEmpty ? 'Full name is required' : null;

  static String? username(String? value) {
    final String normalized = (value ?? '').trim();
    if (normalized.isEmpty) {
      return 'Username is required';
    }
    if (normalized.length < 4) {
      return 'Username must be at least 4 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(normalized)) {
      return 'Username can only contain letters, numbers, "." and "_"';
    }
    return null;
  }

  /// Minimum 8 characters, at least one uppercase, one lowercase, one digit,
  /// and one special character.
  static String? password(String? value) {
    final String normalized = value ?? '';
    if (normalized.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(normalized)) {
      return 'Password must contain an uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(normalized)) {
      return 'Password must contain a lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(normalized)) {
      return 'Password must contain a number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>\[\]\\/~`_+=;-]').hasMatch(normalized)) {
      return 'Password must contain a special character';
    }
    return null;
  }

  static String? confirmPassword(String? password, String? confirmation) =>
      password != confirmation ? 'Passwords do not match' : null;

  static String? mpin(String? value) {
    final String normalized = value ?? '';
    if (normalized.length != 4 || int.tryParse(normalized) == null) {
      return 'MPIN must be exactly 4 digits';
    }
    return null;
  }

  static String? confirmMpin(String? mpin, String? confirmation) =>
      mpin != confirmation ? 'MPIN does not match' : null;
}
