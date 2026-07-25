import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/controllers/collection_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

import 'report_test_fakes.dart';

void main() {
  late StubReportRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = StubReportRepository();
    container = ProviderContainer(
      overrides: [reportRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('daily collection defaults to today', () async {
    final CollectionReportState state = await container.read(
      collectionReportControllerProvider(ReportType.dailyCollection).future,
    );

    expect(state.query.range.period, ReportPeriod.today);
    expect(state.query.filter.statuses, isEmpty);
  });

  test('weekly and monthly collection default to their own period', () async {
    final CollectionReportState weekly = await container.read(
      collectionReportControllerProvider(ReportType.weeklyCollection).future,
    );
    final CollectionReportState monthly = await container.read(
      collectionReportControllerProvider(ReportType.monthlyCollection).future,
    );

    expect(weekly.query.range.period, ReportPeriod.thisWeek);
    expect(monthly.query.range.period, ReportPeriod.thisMonth);
  });

  test('missed collections pins the missed status filter by default', () async {
    final CollectionReportState state = await container.read(
      collectionReportControllerProvider(
        ReportType.missedCollections,
      ).future,
    );

    expect(state.query.filter.statuses, <PaymentStatus>{PaymentStatus.missed});
  });

  test('search debounces before reloading with the term', () async {
    await container.read(
      collectionReportControllerProvider(ReportType.dailyCollection).future,
    );

    await container
        .read(collectionReportControllerProvider(ReportType.dailyCollection).notifier)
        .search('anbu', immediate: true);

    final CollectionReportState state = container
        .read(collectionReportControllerProvider(ReportType.dailyCollection))
        .requireValue;
    expect(state.query.filter.searchTerm, 'anbu');
  });

  test('setPeriod reloads with the new range', () async {
    await container.read(
      collectionReportControllerProvider(ReportType.dailyCollection).future,
    );

    await container
        .read(
          collectionReportControllerProvider(ReportType.dailyCollection).notifier,
        )
        .setPeriod(ReportPeriod.thisMonth);

    final CollectionReportState state = container
        .read(collectionReportControllerProvider(ReportType.dailyCollection))
        .requireValue;
    expect(state.query.range.period, ReportPeriod.thisMonth);
  });

  test('applyFilter narrows by customer and updates sort', () async {
    await container.read(
      collectionReportControllerProvider(ReportType.dailyCollection).future,
    );

    await container
        .read(
          collectionReportControllerProvider(ReportType.dailyCollection).notifier,
        )
        .applyFilter(
          const ReportFilter(customerId: 'customer-1'),
          sort: ReportSort.amountHighest,
        );

    final CollectionReportState state = container
        .read(collectionReportControllerProvider(ReportType.dailyCollection))
        .requireValue;
    expect(state.query.filter.customerId, 'customer-1');
    expect(state.query.sort, ReportSort.amountHighest);
  });

  test('loadMore appends the next page', () async {
    final _PagedStub paged = _PagedStub();
    final ProviderContainer pagedContainer = ProviderContainer(
      overrides: [reportRepositoryProvider.overrideWithValue(paged)],
    );
    addTearDown(pagedContainer.dispose);

    await pagedContainer.read(
      collectionReportControllerProvider(ReportType.paymentHistory).future,
    );
    await pagedContainer
        .read(
          collectionReportControllerProvider(ReportType.paymentHistory).notifier,
        )
        .loadMore();

    final CollectionReportState state = pagedContainer
        .read(collectionReportControllerProvider(ReportType.paymentHistory))
        .requireValue;
    expect(state.items, hasLength(30));
    expect(state.query.page, 2);
  });
}

final class _PagedStub extends StubReportRepository {
  @override
  Future<CollectionPage> getCollectionEntries(
    ReportType type,
    ReportQuery query,
  ) async {
    const int total = 30;
    final int start = (query.page - 1) * query.pageSize;
    final int end = (start + query.pageSize).clamp(0, total);
    return CollectionPage(
      items: <Collection>[
        for (int i = start; i < end; i++)
          Collection(
            id: 'c$i',
            collectionCode: 'COL-$i',
            customerId: 'customer-1',
            scheduledDate: DateTime.utc(2026, 7, 24),
            dueAmountMinor: 5000,
            paidAmountMinor: 5000,
            remainingAmountMinor: 0,
            status: PaymentStatus.paid,
            paymentMethod: PaymentMethod.cash,
            collectorId: 'collector-1',
            notes: '',
            syncStatus: CollectionSyncStatus.pending,
            createdAt: DateTime.utc(2026, 7, 20),
            updatedAt: DateTime.utc(2026, 7, 20),
            paymentDate: DateTime.utc(2026, 7, 24),
          ),
      ],
      total: total,
      page: query.page,
      pageSize: query.pageSize,
    );
  }
}
