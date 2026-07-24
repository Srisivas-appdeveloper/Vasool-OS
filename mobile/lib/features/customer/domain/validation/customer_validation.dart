abstract final class CustomerValidation {
  static String? fullName(String? value) {
    final String normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return 'Name is required';
    }
    if (normalized.length < 2 || normalized.length > 120) {
      return 'Enter a name between 2 and 120 characters';
    }
    if (!RegExp(
      r"^[\p{L}][\p{L}\p{M} .'-]*$",
      unicode: true,
    ).hasMatch(normalized)) {
      return 'Enter a valid name';
    }
    return null;
  }

  static String? phone(String? value, {bool required = true}) {
    final String normalized = digits(value);
    if (normalized.isEmpty && !required) {
      return null;
    }
    if (normalized.length != 10 ||
        !RegExp(r'^[6-9]\d{9}$').hasMatch(normalized)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    final String normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    if (normalized.length > 254 ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? pinCode(String? value) {
    if (!RegExp(r'^[1-9]\d{5}$').hasMatch(digits(value))) {
      return 'Enter a valid 6-digit PIN code';
    }
    return null;
  }

  static String? aadhaar(String? value) {
    final String normalized = digits(value);
    if (normalized.isEmpty) {
      return null;
    }
    if (!RegExp(r'^[2-9]\d{11}$').hasMatch(normalized)) {
      return 'Enter a valid 12-digit Aadhaar number';
    }
    return null;
  }

  static String? pan(String? value) {
    final String normalized = value?.trim().toUpperCase() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(normalized)) {
      return 'Enter a valid PAN number';
    }
    return null;
  }

  static String? positiveAmount(String? value, {String label = 'Amount'}) {
    final int? minor = amountToMinor(value);
    if (minor == null || minor <= 0) {
      return '$label must be greater than zero';
    }
    return null;
  }

  static String? interestRate(String? value) {
    final double? rate = double.tryParse(value?.trim() ?? '');
    if (rate == null || rate < 0 || rate > 100) {
      return 'Enter an interest rate from 0 to 100';
    }
    return null;
  }

  static String? dateRange(DateTime startDate, DateTime endDate) {
    if (endDate.isBefore(startDate)) {
      return 'End date cannot be before start date';
    }
    return null;
  }

  static int? amountToMinor(String? value) {
    final String normalized = (value ?? '').replaceAll(',', '').trim();
    final double? amount = double.tryParse(normalized);
    if (amount == null || !amount.isFinite) {
      return null;
    }
    return (amount * 100).round();
  }

  static String digits(String? value) =>
      (value ?? '').replaceAll(RegExp(r'\D'), '');
}
