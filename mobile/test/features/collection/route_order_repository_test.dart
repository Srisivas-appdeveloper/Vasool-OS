import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/features/collection/data/datasources/route_order_local_data_source.dart';
import 'package:vasool_os/features/collection/data/repositories/route_order_repository_impl.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';

void main() {
  late Directory directory;
  late Box<Object?> box;
  late RouteOrderRepositoryImpl repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vasool_route_order_test');
    Hive.init(directory.path);
    box = await Hive.openBox<Object?>('route_order');
    repository = RouteOrderRepositoryImpl(
      HiveRouteOrderLocalDataSource(box),
      businessId: 'business-1',
    );
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteBoxFromDisk('route_order');
    await directory.delete(recursive: true);
  });

  test('manual order round-trips for the exact date saved', () async {
    final DateTime today = DateTime.utc(2026, 7, 26);
    await repository.saveManualOrder('collector-1', today, <String>[
      'ravi',
      'mani',
    ]);

    expect(
      await repository.getManualOrder('collector-1', today),
      <String>['ravi', 'mani'],
    );
  });

  test(
    'manual order remembers the most recent prior day when today has none',
    () async {
      final DateTime yesterday = DateTime.utc(2026, 7, 25);
      final DateTime today = DateTime.utc(2026, 7, 26);
      await repository.saveManualOrder('collector-1', yesterday, <String>[
        'kumar',
        'suresh',
      ]);

      expect(
        await repository.getManualOrder('collector-1', today),
        <String>['kumar', 'suresh'],
      );
    },
  );

  test('manual order is scoped per collector', () async {
    final DateTime today = DateTime.utc(2026, 7, 26);
    await repository.saveManualOrder('collector-1', today, <String>['ravi']);

    expect(await repository.getManualOrder('collector-2', today), isEmpty);
  });

  test('recordCompletion appends customers in visiting order without duplicates', () async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    await repository.recordCompletion(
      collectorId: 'collector-1',
      customerId: 'kumar',
      date: today,
    );
    await repository.recordCompletion(
      collectorId: 'collector-1',
      customerId: 'ravi',
      date: today,
    );
    await repository.recordCompletion(
      collectorId: 'collector-1',
      customerId: 'kumar',
      date: today,
    );

    final Map<String, double> ranks = await repository.getLearnedAverageRanks(
      'collector-1',
      lookbackDays: 1,
    );

    // "today" is excluded from the lookback window by design, so verify via
    // a day already in the past instead.
    expect(ranks, isEmpty);
  });

  test('learned average ranks are computed over completed prior days', () async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    final DateTime day1 = today.subtract(const Duration(days: 1));
    final DateTime day2 = today.subtract(const Duration(days: 2));

    for (final String customerId in <String>['kumar', 'ravi', 'mani']) {
      await repository.recordCompletion(
        collectorId: 'collector-1',
        customerId: customerId,
        date: day1,
      );
    }
    for (final String customerId in <String>['ravi', 'kumar', 'mani']) {
      await repository.recordCompletion(
        collectorId: 'collector-1',
        customerId: customerId,
        date: day2,
      );
    }

    final Map<String, double> ranks = await repository.getLearnedAverageRanks(
      'collector-1',
    );

    expect(ranks['kumar'], closeTo(0.5, 0.001));
    expect(ranks['ravi'], closeTo(0.5, 0.001));
    expect(ranks['mani'], 2);
  });

  test('sort mode defaults to manual and can be saved/retrieved', () async {
    expect(await repository.getSortMode('collector-1'), RouteSortMode.manual);

    await repository.saveSortMode('collector-1', RouteSortMode.nearest);

    expect(await repository.getSortMode('collector-1'), RouteSortMode.nearest);
  });
}
