import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<CollectionCalendarController, DateTime>
collectionCalendarDateProvider =
    NotifierProvider<CollectionCalendarController, DateTime>(
      CollectionCalendarController.new,
    );

final class CollectionCalendarController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final DateTime now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day);
  }

  void select(DateTime value) {
    state = DateTime.utc(value.year, value.month, value.day);
  }
}
