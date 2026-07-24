import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';

final customerDetailsProvider = FutureProvider.family<Customer?, String>(
  (Ref ref, String customerId) =>
      ref.watch(getCustomerProvider).call(customerId),
);
