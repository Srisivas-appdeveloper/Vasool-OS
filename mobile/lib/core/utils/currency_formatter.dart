import 'package:intl/intl.dart';

final class AppCurrencyFormatter {
  const AppCurrencyFormatter();

  String format(
    num value, {
    required String locale,
    String currencyCode = 'INR',
  }) => NumberFormat.currency(
    locale: locale,
    name: currencyCode,
    decimalDigits: value % 1 == 0 ? 0 : 2,
  ).format(value);
}
