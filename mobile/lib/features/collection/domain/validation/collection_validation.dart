import 'package:vasool_os/features/collection/domain/entities/collection.dart';

abstract final class CollectionValidation {
  static String? paymentAmount(String? value, {required int maximumMinor}) {
    final int? minor = amountToMinor(value);
    if (minor == null || minor <= 0) {
      return 'Payment amount must be greater than zero';
    }
    if (minor > maximumMinor) {
      return 'Payment cannot exceed the remaining amount';
    }
    return null;
  }

  static String? paymentDate(DateTime? value, {DateTime? now}) {
    if (value == null) {
      return 'Select a payment date';
    }
    final DateTime today = _dateOnly(now ?? DateTime.now());
    if (_dateOnly(value).isAfter(today)) {
      return 'Payment date cannot be in the future';
    }
    return null;
  }

  static String? requiredStatusNote(
    String? value, {
    required PaymentStatus status,
    required bool required,
  }) {
    if (!required) {
      return null;
    }
    if ((status == PaymentStatus.missed || status == PaymentStatus.cancelled) &&
        (value?.trim().isEmpty ?? true)) {
      return 'Add a note for ${status.name} collections';
    }
    return null;
  }

  static int? amountToMinor(String? value) {
    final String normalized = (value ?? '').replaceAll(',', '').trim();
    final RegExpMatch? match = RegExp(
      r'^(\d+)(?:\.(\d{1,2}))?$',
    ).firstMatch(normalized);
    if (match == null) {
      return null;
    }
    final int whole = int.parse(match.group(1)!);
    final String fraction = (match.group(2) ?? '').padRight(2, '0');
    return whole * 100 + (fraction.isEmpty ? 0 : int.parse(fraction));
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
}
