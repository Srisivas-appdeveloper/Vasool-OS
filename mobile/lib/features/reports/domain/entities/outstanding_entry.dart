import 'package:equatable/equatable.dart';

enum OutstandingSort { balanceHighest, balanceLowest, nameAscending }

final class OutstandingQuery extends Equatable {
  const OutstandingQuery({
    this.searchTerm = '',
    this.sort = OutstandingSort.balanceHighest,
    this.page = 1,
    this.pageSize = 20,
  }) : assert(page > 0),
       assert(pageSize > 0);

  final int page;
  final int pageSize;
  final String searchTerm;
  final OutstandingSort sort;

  OutstandingQuery copyWith({
    String? searchTerm,
    OutstandingSort? sort,
    int? page,
    int? pageSize,
  }) => OutstandingQuery(
    searchTerm: searchTerm ?? this.searchTerm,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => <Object?>[searchTerm, sort, page, pageSize];
}

/// One row of the Outstanding Report: a customer with an open balance.
final class OutstandingEntry extends Equatable {
  const OutstandingEntry({
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.outstandingMinor,
    required this.isOverdue,
    this.lastPaymentDate,
  });

  final String customerCode;
  final String customerId;
  final String customerName;
  final bool isOverdue;
  final DateTime? lastPaymentDate;
  final int outstandingMinor;

  @override
  List<Object?> get props => <Object?>[
    customerId,
    customerName,
    customerCode,
    outstandingMinor,
    isOverdue,
    lastPaymentDate,
  ];
}

final class OutstandingPage extends Equatable {
  const OutstandingPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<OutstandingEntry> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => <Object?>[items, total, page, pageSize];
}
