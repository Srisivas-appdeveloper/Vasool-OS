import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/customer/domain/usecases/delete_customer.dart';
import 'package:vasool_os/features/customer/domain/usecases/get_customer.dart';
import 'package:vasool_os/features/customer/domain/usecases/get_customers.dart';
import 'package:vasool_os/features/customer/domain/usecases/save_customer.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';

final Provider<UuidGenerator> customerUuidGeneratorProvider =
    Provider<UuidGenerator>((Ref ref) => SecureUuidV4Generator());

final Provider<String> customerBusinessIdProvider = Provider<String>((Ref ref) {
  final String? businessId = ref
      .watch(authenticationControllerProvider)
      .value
      ?.user
      .businessId;
  if (businessId == null || businessId.isEmpty) {
    throw StateError('An authenticated business is required.');
  }
  return businessId;
});

final Provider<CustomerLocalDataSource> customerLocalDataSourceProvider =
    Provider<CustomerLocalDataSource>(
      (Ref ref) => HiveCustomerLocalDataSource(
        ref.watch(localDatabaseProvider).customers,
        businessId: ref.watch(customerBusinessIdProvider),
      ),
    );

final Provider<CustomerRepository> customerRepositoryProvider =
    Provider<CustomerRepository>((Ref ref) {
      return CustomerRepositoryImpl(
        local: ref.watch(customerLocalDataSourceProvider),
        pendingChanges: ref.watch(pendingChangesQueueProvider),
        logger: ref.watch(appLoggerProvider),
        uuidGenerator: ref.watch(customerUuidGeneratorProvider),
        businessId: ref.watch(customerBusinessIdProvider),
      );
    });

final Provider<GetCustomers> getCustomersProvider = Provider<GetCustomers>(
  (Ref ref) => GetCustomers(ref.watch(customerRepositoryProvider)),
);

final Provider<GetCustomer> getCustomerProvider = Provider<GetCustomer>(
  (Ref ref) => GetCustomer(ref.watch(customerRepositoryProvider)),
);

final Provider<SaveCustomer> saveCustomerProvider = Provider<SaveCustomer>(
  (Ref ref) => SaveCustomer(ref.watch(customerRepositoryProvider)),
);

final Provider<DeleteCustomer> deleteCustomerProvider =
    Provider<DeleteCustomer>(
      (Ref ref) => DeleteCustomer(ref.watch(customerRepositoryProvider)),
    );
