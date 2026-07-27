import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

final class PaymentInput extends Equatable {
  const PaymentInput({
    required this.amountMinor,
    required this.paymentMethod,
    required this.paymentDate,
    this.notes = '',
  });

  final int amountMinor;
  final PaymentMethod paymentMethod;
  final DateTime paymentDate;
  final String notes;

  @override
  List<Object?> get props => <Object?>[
    amountMinor,
    paymentMethod,
    paymentDate,
    notes,
  ];
}

final class CollectionPolicy {
  const CollectionPolicy({
    this.requireMissedNotes = true,
    this.requireCancelledNotes = true,
    this.requireSkipNotes = false,
  });

  final bool requireCancelledNotes;
  final bool requireMissedNotes;
  final bool requireSkipNotes;
}
