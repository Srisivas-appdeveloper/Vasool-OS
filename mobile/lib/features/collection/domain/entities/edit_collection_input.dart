import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

final class EditCollectionInput extends Equatable {
  const EditCollectionInput({
    required this.amountMinor,
    required this.paymentMethod,
    required this.paymentDate,
    required this.reason,
    this.notes = '',
  });

  final int amountMinor;
  final PaymentMethod paymentMethod;
  final DateTime paymentDate;
  final String reason;
  final String notes;

  @override
  List<Object?> get props => <Object?>[
        amountMinor,
        paymentMethod,
        paymentDate,
        reason,
        notes,
      ];
}
