import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

/// One row of a customer's collection history / payment timeline.
final class CustomerLedgerEntry extends Equatable {
  const CustomerLedgerEntry({
    required this.collectionId,
    required this.scheduledDate,
    required this.dueAmountMinor,
    required this.paidAmountMinor,
    required this.status,
    required this.paymentMethod,
    this.paymentDate,
    this.notes = '',
  });

  final String collectionId;
  final int dueAmountMinor;
  final String notes;
  final int paidAmountMinor;
  final DateTime? paymentDate;
  final PaymentMethod paymentMethod;
  final DateTime scheduledDate;
  final PaymentStatus status;

  @override
  List<Object?> get props => <Object?>[
    collectionId,
    scheduledDate,
    dueAmountMinor,
    paidAmountMinor,
    status,
    paymentMethod,
    paymentDate,
    notes,
  ];
}

/// The full picture for one customer: profile, loan figures (read from the
/// customer's own loan totals), and their collection history.
final class CustomerLedger extends Equatable {
  const CustomerLedger({required this.customer, required this.entries});

  final Customer customer;
  final List<CustomerLedgerEntry> entries;

  @override
  List<Object?> get props => <Object?>[customer, entries];
}
