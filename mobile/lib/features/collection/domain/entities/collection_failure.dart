enum CollectionFailureType {
  notFound,
  customerNotFound,
  invalidPayment,
  invalidTransition,
  notesRequired,
  unauthorized,
  storage,
  unknown,
}

final class CollectionFailure implements Exception {
  const CollectionFailure(this.type, {this.technicalMessage});

  final String? technicalMessage;
  final CollectionFailureType type;

  String get userMessage => switch (type) {
    CollectionFailureType.notFound => 'Collection not found.',
    CollectionFailureType.customerNotFound =>
      'The customer no longer exists on this device.',
    CollectionFailureType.invalidPayment =>
      'Enter a payment between zero and the remaining amount.',
    CollectionFailureType.invalidTransition =>
      'This collection can no longer be changed.',
    CollectionFailureType.notesRequired =>
      'Add a note explaining this collection status.',
    CollectionFailureType.unauthorized =>
      'You are not authorized to edit this collection.',
    CollectionFailureType.storage =>
      'The collection could not be saved on this device.',
    CollectionFailureType.unknown =>
      'The collection could not be updated. Please try again.',
  };

  @override
  String toString() => 'CollectionFailure(${type.name})';
}
