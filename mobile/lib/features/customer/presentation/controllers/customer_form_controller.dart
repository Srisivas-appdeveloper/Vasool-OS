import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_failure.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';

final NotifierProvider<CustomerFormController, CustomerFormState>
customerFormControllerProvider =
    NotifierProvider<CustomerFormController, CustomerFormState>(
      CustomerFormController.new,
    );

final class CustomerFormState extends Equatable {
  const CustomerFormState({
    this.original,
    this.fullName = '',
    this.mobileNumber = '',
    this.alternateNumber = '',
    this.email = '',
    this.address = '',
    this.city = '',
    this.region = '',
    this.pinCode = '',
    this.aadhaarNumber = '',
    this.panNumber = '',
    this.photoPath = '',
    this.notes = '',
    this.status = CustomerStatus.active,
    this.loanAmount = '',
    this.interestType = InterestType.flat,
    this.interestRate = '',
    this.startDate,
    this.endDate,
    this.loanDuration = LoanDuration.oneMonth,
    this.collectionType = CollectionType.daily,
    this.collectionAmount = '',
    this.isSaving = false,
    this.errorMessage,
  });

  final String aadhaarNumber;
  final String address;
  final String alternateNumber;
  final String city;
  final String collectionAmount;
  final CollectionType collectionType;
  final String? errorMessage;
  final String email;
  final DateTime? endDate;
  final String fullName;
  final String interestRate;
  final InterestType interestType;
  final bool isSaving;
  final String loanAmount;
  final LoanDuration loanDuration;
  final String mobileNumber;
  final String notes;
  final Customer? original;
  final String panNumber;
  final String photoPath;
  final String pinCode;
  final String region;
  final DateTime? startDate;
  final CustomerStatus status;

  bool get isEditing => original != null;

  int get totalCollectionDays {
    if (startDate == null || endDate == null) return 0;
    final int diff = endDate!.difference(startDate!).inDays;
    return diff <= 0 ? 1 : diff;
  }

  int get expectedInstallments {
    final int? loanMinor = CustomerValidation.amountToMinor(loanAmount);
    final int? colMinor = CustomerValidation.amountToMinor(collectionAmount);
    if (loanMinor != null && colMinor != null && colMinor > 0) {
      return (loanMinor / colMinor).ceil();
    }
    final int days = totalCollectionDays;
    if (days <= 0) return 0;
    return switch (collectionType) {
      CollectionType.daily => days,
      CollectionType.weekly => (days / 7).ceil(),
      CollectionType.monthly => (days / 30).ceil(),
      CollectionType.custom => days,
    };
  }

  CustomerFormState copyWith({
    String? aadhaarNumber,
    String? address,
    String? alternateNumber,
    String? city,
    String? collectionAmount,
    CollectionType? collectionType,
    String? errorMessage,
    bool clearError = false,
    String? email,
    DateTime? endDate,
    String? fullName,
    String? interestRate,
    InterestType? interestType,
    bool? isSaving,
    String? loanAmount,
    LoanDuration? loanDuration,
    String? mobileNumber,
    String? notes,
    Customer? original,
    String? panNumber,
    String? photoPath,
    String? pinCode,
    String? region,
    DateTime? startDate,
    CustomerStatus? status,
  }) => CustomerFormState(
    aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
    address: address ?? this.address,
    alternateNumber: alternateNumber ?? this.alternateNumber,
    city: city ?? this.city,
    collectionAmount: collectionAmount ?? this.collectionAmount,
    collectionType: collectionType ?? this.collectionType,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    email: email ?? this.email,
    endDate: endDate ?? this.endDate,
    fullName: fullName ?? this.fullName,
    interestRate: interestRate ?? this.interestRate,
    interestType: interestType ?? this.interestType,
    isSaving: isSaving ?? this.isSaving,
    loanAmount: loanAmount ?? this.loanAmount,
    loanDuration: loanDuration ?? this.loanDuration,
    mobileNumber: mobileNumber ?? this.mobileNumber,
    notes: notes ?? this.notes,
    original: original ?? this.original,
    panNumber: panNumber ?? this.panNumber,
    photoPath: photoPath ?? this.photoPath,
    pinCode: pinCode ?? this.pinCode,
    region: region ?? this.region,
    startDate: startDate ?? this.startDate,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => <Object?>[
    original,
    fullName,
    mobileNumber,
    alternateNumber,
    email,
    address,
    city,
    region,
    pinCode,
    aadhaarNumber,
    panNumber,
    photoPath,
    notes,
    status,
    loanAmount,
    interestType,
    interestRate,
    startDate,
    endDate,
    loanDuration,
    collectionType,
    collectionAmount,
    isSaving,
    errorMessage,
  ];
}

final class CustomerFormController extends Notifier<CustomerFormState> {
  @override
  CustomerFormState build() => const CustomerFormState();

  void initialize(Customer? customer) {
    if (customer == null) {
      final DateTime now = DateUtils.dateOnly(DateTime.now());
      final DateTime defaultEnd = calculateEndDateFromDuration(
        now,
        LoanDuration.oneMonth,
      );
      state = CustomerFormState(
        startDate: now,
        endDate: defaultEnd,
        loanDuration: LoanDuration.oneMonth,
      );
      return;
    }
    final int monthDiff =
        (customer.loan.endDate.year - customer.loan.startDate.year) * 12 +
        (customer.loan.endDate.month - customer.loan.startDate.month);
    final LoanDuration duration = LoanDuration.fromMonths(monthDiff);
    state = CustomerFormState(
      original: customer,
      fullName: customer.fullName,
      mobileNumber: customer.mobileNumber,
      alternateNumber: customer.alternateNumber ?? '',
      email: customer.email ?? '',
      address: customer.address,
      city: customer.city,
      region: customer.state,
      pinCode: customer.pinCode,
      aadhaarNumber: customer.aadhaarNumber ?? '',
      panNumber: customer.panNumber ?? '',
      photoPath: customer.photoPath ?? '',
      notes: customer.notes,
      status: customer.status,
      loanAmount: _major(customer.loan.loanAmountMinor),
      interestType: customer.loan.interestType,
      interestRate: customer.loan.interestRatePercent.toString(),
      startDate: customer.loan.startDate,
      endDate: customer.loan.endDate,
      loanDuration: duration,
      collectionType: customer.loan.collectionType,
      collectionAmount: _major(customer.loan.collectionAmountMinor),
    );
  }

  void update(CustomerFormState Function(CustomerFormState) change) {
    final CustomerFormState nextState = change(state).copyWith(clearError: true);

    // Automatically recalculate end date if duration is predefined
    if (nextState.loanDuration != LoanDuration.custom &&
        nextState.startDate != null) {
      final DateTime newEndDate = calculateEndDateFromDuration(
        nextState.startDate!,
        nextState.loanDuration,
      );
      state = nextState.copyWith(endDate: newEndDate);
    } else {
      state = nextState;
    }
  }

  Future<Customer?> save() async {
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final DateTime now = DateTime.now().toUtc();
      final UuidGenerator uuid = ref.read(customerUuidGeneratorProvider);
      final String id = state.original?.id ?? uuid.generate();
      final int loanAmount = CustomerValidation.amountToMinor(
        state.loanAmount,
      )!;
      final int collectionAmount = CustomerValidation.amountToMinor(
        state.collectionAmount,
      )!;
      final int paid = state.original?.loan.totalPaidMinor ?? 0;
      final int remaining = loanAmount > paid ? loanAmount - paid : 0;
      final Customer customer = Customer(
        id: id,
        customerCode:
            state.original?.customerCode ??
            'CUS-${id.replaceAll('-', '').substring(0, 8).toUpperCase()}',
        fullName: state.fullName,
        mobileNumber: state.mobileNumber,
        alternateNumber: _nullable(state.alternateNumber),
        email: _nullable(state.email),
        address: state.address,
        city: state.city,
        state: state.region,
        pinCode: state.pinCode,
        aadhaarNumber: _nullable(state.aadhaarNumber),
        panNumber: _nullable(state.panNumber),
        photoPath: _nullable(state.photoPath),
        status: state.status,
        notes: state.notes,
        loan: LoanInformation(
          loanAmountMinor: loanAmount,
          interestType: state.interestType,
          interestRateBasisPoints:
              ((double.tryParse(state.interestRate) ?? 0) * 100).round(),
          startDate: state.startDate!.toUtc(),
          endDate: state.endDate!.toUtc(),
          collectionType: state.collectionType,
          collectionAmountMinor: collectionAmount,
          outstandingAmountMinor: remaining,
          totalPaidMinor: paid,
          balanceMinor: remaining,
        ),
        createdAt: state.original?.createdAt ?? now,
        updatedAt: now,
      );
      final Customer saved = await ref
          .read(saveCustomerProvider)
          .call(customer);
      state = state.copyWith(isSaving: false, original: saved);
      ref
          .read(appInvalidatorProvider)
          .invalidateCustomers(customerId: saved.id);
      return saved;
    } on CustomerFailure catch (error) {
      state = state.copyWith(isSaving: false, errorMessage: error.userMessage);
      return null;
    } on Object {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Customer could not be saved. Please try again.',
      );
      return null;
    }
  }

  String _major(int minor) => (minor / 100).toStringAsFixed(2);

  String? _nullable(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
