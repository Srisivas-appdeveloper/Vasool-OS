import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

enum CollectionSort { scheduledAscending, scheduledDescending, amountHighest }

final class CollectionFilter extends Equatable {
  const CollectionFilter({
    this.statuses = const <PaymentStatus>{},
    this.syncStatuses = const <CollectionSyncStatus>{},
    this.paymentMethods = const <PaymentMethod>{},
    this.overdueOnly = false,
  });

  final bool overdueOnly;
  final Set<PaymentMethod> paymentMethods;
  final Set<PaymentStatus> statuses;
  final Set<CollectionSyncStatus> syncStatuses;

  bool get isActive =>
      statuses.isNotEmpty ||
      syncStatuses.isNotEmpty ||
      paymentMethods.isNotEmpty ||
      overdueOnly;

  @override
  List<Object?> get props => <Object?>[
    statuses,
    syncStatuses,
    paymentMethods,
    overdueOnly,
  ];
}

final class CollectionQuery extends Equatable {
  const CollectionQuery({
    this.searchTerm = '',
    this.filter = const CollectionFilter(),
    this.startDate,
    this.endDate,
    this.sort = CollectionSort.scheduledAscending,
    this.page = 1,
    this.pageSize = 20,
  }) : assert(page > 0),
       assert(pageSize > 0);

  final DateTime? endDate;
  final CollectionFilter filter;
  final int page;
  final int pageSize;
  final String searchTerm;
  final CollectionSort sort;
  final DateTime? startDate;

  CollectionQuery copyWith({
    String? searchTerm,
    CollectionFilter? filter,
    DateTime? startDate,
    DateTime? endDate,
    CollectionSort? sort,
    int? page,
    int? pageSize,
  }) => CollectionQuery(
    searchTerm: searchTerm ?? this.searchTerm,
    filter: filter ?? this.filter,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => <Object?>[
    searchTerm,
    filter,
    startDate,
    endDate,
    sort,
    page,
    pageSize,
  ];
}

final class CollectionPage extends Equatable {
  const CollectionPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<Collection> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => <Object?>[items, total, page, pageSize];
}

final class CollectionTotals extends Equatable {
  const CollectionTotals({
    required this.dueAmountMinor,
    required this.paidAmountMinor,
    required this.outstandingAmountMinor,
    required this.completedCount,
    required this.pendingCount,
  });

  final int completedCount;
  final int dueAmountMinor;
  final int outstandingAmountMinor;
  final int paidAmountMinor;
  final int pendingCount;

  @override
  List<Object?> get props => <Object?>[
    dueAmountMinor,
    paidAmountMinor,
    outstandingAmountMinor,
    completedCount,
    pendingCount,
  ];
}
