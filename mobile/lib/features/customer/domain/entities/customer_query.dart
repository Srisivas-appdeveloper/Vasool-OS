import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

final class CustomerFilter extends Equatable {
  const CustomerFilter({
    this.statuses = const <CustomerStatus>{},
    this.collectionTypes = const <CollectionType>{},
  });

  final Set<CollectionType> collectionTypes;
  final Set<CustomerStatus> statuses;

  bool get isActive => statuses.isNotEmpty || collectionTypes.isNotEmpty;

  CustomerFilter copyWith({
    Set<CustomerStatus>? statuses,
    Set<CollectionType>? collectionTypes,
  }) => CustomerFilter(
    statuses: statuses ?? this.statuses,
    collectionTypes: collectionTypes ?? this.collectionTypes,
  );

  @override
  List<Object?> get props => <Object?>[statuses, collectionTypes];
}

final class CustomerQuery extends Equatable {
  const CustomerQuery({
    this.searchTerm = '',
    this.filter = const CustomerFilter(),
    this.page = 1,
    this.pageSize = 20,
  }) : assert(page > 0),
       assert(pageSize > 0);

  final CustomerFilter filter;
  final int page;
  final int pageSize;
  final String searchTerm;

  CustomerQuery copyWith({
    String? searchTerm,
    CustomerFilter? filter,
    int? page,
    int? pageSize,
  }) => CustomerQuery(
    searchTerm: searchTerm ?? this.searchTerm,
    filter: filter ?? this.filter,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => <Object?>[searchTerm, filter, page, pageSize];
}

final class CustomerPage extends Equatable {
  const CustomerPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<Customer> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => <Object?>[items, total, page, pageSize];
}
