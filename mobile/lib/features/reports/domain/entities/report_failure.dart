enum ReportFailureType { aggregation, storage, unknown }

final class ReportFailure implements Exception {
  const ReportFailure(this.type, {this.technicalMessage});

  final String? technicalMessage;
  final ReportFailureType type;

  String get userMessage => switch (type) {
    ReportFailureType.aggregation =>
      'This report could not be calculated from device data.',
    ReportFailureType.storage => 'Report data could not be read on this device.',
    ReportFailureType.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => 'ReportFailure($type)';
}
