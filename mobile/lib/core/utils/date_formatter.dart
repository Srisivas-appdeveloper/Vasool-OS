import 'package:intl/intl.dart';

final class AppDateFormatter {
  const AppDateFormatter();

  String date(DateTime value, String locale) =>
      DateFormat.yMMMd(locale).format(value.toLocal());

  String dateTime(DateTime value, String locale) =>
      DateFormat.yMMMd(locale).add_jm().format(value.toLocal());

  String time(DateTime value, String locale) =>
      DateFormat.jm(locale).format(value.toLocal());
}
