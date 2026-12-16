import 'package:equatable/equatable.dart';
import '../../../Invoices/data/model/invoice_model.dart';
import '../../data/model/customer_model.dart';

enum CustomerDetailStatus { initial, loading, success, failure }

class CustomerDetailState extends Equatable {
  final CustomerDetailStatus status;
  final CustomerModel? customer;
  final List<InvoiceModel> invoices;
  final String? errorMessage;

  const CustomerDetailState({
    this.status = CustomerDetailStatus.initial,
    this.customer,
    this.invoices = const [],
    this.errorMessage,
  });

  bool get isLoading => status == CustomerDetailStatus.loading;

  CustomerDetailState copyWith({
    CustomerDetailStatus? status,
    CustomerModel? customer,
    List<InvoiceModel>? invoices,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerDetailState(
      status: status ?? this.status,
      customer: customer ?? this.customer,
      invoices: invoices ?? this.invoices,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, customer, invoices, errorMessage];
}
