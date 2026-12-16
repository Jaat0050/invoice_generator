import 'package:equatable/equatable.dart';
import '../../data/model/customer_model.dart';

enum CustomerFormStatus { initial, loading, buttonLoading, success, failure }

class CustomerFormState extends Equatable {
  final CustomerFormStatus status;
  final CustomerModel? savedCustomer;
  final String? errorMessage;

  const CustomerFormState({
    this.status = CustomerFormStatus.initial,
    this.savedCustomer,
    this.errorMessage,
  });

  bool get isButtonLoading => status == CustomerFormStatus.buttonLoading;

  CustomerFormState copyWith({
    CustomerFormStatus? status,
    CustomerModel? savedCustomer,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerFormState(
      status: status ?? this.status,
      savedCustomer: savedCustomer ?? this.savedCustomer,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, savedCustomer, errorMessage];
}
