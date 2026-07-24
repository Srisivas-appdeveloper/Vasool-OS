enum CustomerFailureType {
  notFound,
  duplicateMobile,
  invalidData,
  storage,
  unknown,
}

final class CustomerFailure implements Exception {
  const CustomerFailure(this.type, {this.technicalMessage});

  final String? technicalMessage;
  final CustomerFailureType type;

  String get userMessage => switch (type) {
    CustomerFailureType.notFound => 'Customer not found.',
    CustomerFailureType.duplicateMobile =>
      'A customer with this mobile number already exists.',
    CustomerFailureType.invalidData =>
      'Check the customer details and try again.',
    CustomerFailureType.storage =>
      'Customer data could not be saved on this device.',
    CustomerFailureType.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => 'CustomerFailure($type)';
}
