import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/presentation/controllers/outstanding_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

import 'report_test_fakes.dart';

void main() {
  late _OutstandingStub repository;
  late ProviderContainer container;

  setUp(() {
    repository = _OutstandingStub();
    container = ProviderContainer(
      overrides: [reportRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('loads the first page of outstanding entries', () async {
    final OutstandingReportState state = await container.read(
      outstandingReportControllerProvider.future,
    );

    expect(state.items, hasLength(20));
    expect(state.total, 25);
    expect(state.hasMore, isTrue);
  });

  test('loadMore appends the next page once', () async {
    await container.read(outstandingReportControllerProvider.future);

    await container
        .read(outstandingReportControllerProvider.notifier)
        .loadMore();

    final OutstandingReportState state = container
        .read(outstandingReportControllerProvider)
        .requireValue;
    expect(state.items, hasLength(25));
    expect(state.query.page, 2);
  });

  test('search resets to page 1 with the new term', () async {
    await container.read(outstandingReportControllerProvider.future);

    await container
        .read(outstandingReportControllerProvider.notifier)
        .search('anbu', immediate: true);

    final OutstandingReportState state = container
        .read(outstandingReportControllerProvider)
        .requireValue;
    expect(state.query.searchTerm, 'anbu');
    expect(state.query.page, 1);
  });

  test('applySort reloads with the new sort', () async {
    await container.read(outstandingReportControllerProvider.future);

    await container
        .read(outstandingReportControllerProvider.notifier)
        .applySort(OutstandingSort.nameAscending);

    final OutstandingReportState state = container
        .read(outstandingReportControllerProvider)
        .requireValue;
    expect(state.query.sort, OutstandingSort.nameAscending);
  });
}

final class _OutstandingStub extends StubReportRepository {
  @override
  Future<OutstandingPage> getOutstandingReport(OutstandingQuery query) async {
    const int total = 25;
    final int start = (query.page - 1) * query.pageSize;
    final int end = (start + query.pageSize).clamp(0, total);
    return OutstandingPage(
      items: <OutstandingEntry>[
        for (int i = start; i < end; i++)
          OutstandingEntry(
            customerId: 'customer-$i',
            customerName: 'Customer $i',
            customerCode: 'CUS-$i',
            outstandingMinor: 100000,
            isOverdue: false,
          ),
      ],
      total: total,
      page: query.page,
      pageSize: query.pageSize,
    );
  }
}
