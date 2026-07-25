import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetCustomerLedger {
  const GetCustomerLedger(this._repository);

  final ReportRepository _repository;

  Future<CustomerLedger?> call(String customerId) =>
      _repository.getCustomerLedger(customerId);
}
