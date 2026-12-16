import 'package:equatable/equatable.dart';
import '../../data/model/customer_model.dart';

enum CustomerListStatus { initial, loading, success, failure }

class CustomerListState extends Equatable {
  final CustomerListStatus status;
  final List<CustomerModel> customers;
  final String searchQuery;
  final String? errorMessage;

  const CustomerListState({
    this.status = CustomerListStatus.initial,
    this.customers = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  bool get isLoading => status == CustomerListStatus.loading;

  CustomerListState copyWith({
    CustomerListStatus? status,
    List<CustomerModel>? customers,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerListState(
      status: status ?? this.status,
      customers: customers ?? this.customers,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, customers, searchQuery, errorMessage];
}
