import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection.freezed.dart';
part 'collection.g.dart';

enum PaymentStatus { pending, paid, partial, missed, cancelled }

enum PaymentMethod { cash, upi, bankTransfer, card, other }

enum CollectionSyncStatus { pending, synced, failed }

enum CollectionSkipReason {
  shopClosed,
  customerNotAvailable,
  willPayLater,
  phoneSwitchedOff,
  requestedEveningVisit,
}

@freezed
abstract class Collection with _$Collection {
  const factory Collection({
    required String id,
    required String collectionCode,
    required String customerId,
    required DateTime scheduledDate,
    required int dueAmountMinor,
    required int paidAmountMinor,
    required int remainingAmountMinor,
    required PaymentStatus status,
    required PaymentMethod paymentMethod,
    required String collectorId,
    required String notes,
    required CollectionSyncStatus syncStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? paymentDate,
    double? latitude,
    double? longitude,
    String? lastSyncError,
    @Default(0) int syncAttemptCount,
    CollectionSkipReason? skipReason,
  }) = _Collection;

  const Collection._();

  factory Collection.fromJson(Map<String, Object?> json) =>
      _$CollectionFromJson(json);

  bool get hasOutstanding => remainingAmountMinor > 0;

  bool get isActionable =>
      status == PaymentStatus.pending ||
      status == PaymentStatus.partial ||
      status == PaymentStatus.missed;

  bool get isSkipped => status == PaymentStatus.missed && skipReason != null;
}
