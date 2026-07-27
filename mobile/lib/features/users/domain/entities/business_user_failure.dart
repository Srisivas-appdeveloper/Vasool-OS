enum BusinessUserFailureType {
  notFound,
  usernameTaken,
  invalidData,
  storage,
  unknown,
}

final class BusinessUserFailure implements Exception {
  const BusinessUserFailure(this.type, {this.technicalMessage});

  final String? technicalMessage;
  final BusinessUserFailureType type;

  String get userMessage => switch (type) {
    BusinessUserFailureType.notFound => 'User not found.',
    BusinessUserFailureType.usernameTaken =>
      'This username is already taken.',
    BusinessUserFailureType.invalidData =>
      'Check the user details and try again.',
    BusinessUserFailureType.storage =>
      'User data could not be saved on this device.',
    BusinessUserFailureType.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => 'BusinessUserFailure($type)';
}
