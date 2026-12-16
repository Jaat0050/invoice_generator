import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repo/customer_repository.dart';
import 'customer_list_event.dart';
import 'customer_list_state.dart';

class CustomerListBloc extends Bloc<CustomerListEvent, CustomerListState> {
  final CustomerRepository repository;

  CustomerListBloc({required this.repository}) : super(const CustomerListState()) {
    on<InitializeCustomersEvent>(_onLoadCustomers);
    on<SearchCustomersEvent>(_onSearchCustomers);
    on<RefreshCustomersEvent>(_onLoadCustomers);
  }

  Future<void> _onLoadCustomers(CustomerListEvent event, Emitter<CustomerListState> emit) async {
    emit(state.copyWith(status: CustomerListStatus.loading, clearError: true));
    try {
      final customers = await repository.getCustomers(
        searchQuery: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
      );
      emit(state.copyWith(status: CustomerListStatus.success, customers: customers));
    } catch (e) {
      emit(state.copyWith(status: CustomerListStatus.failure, errorMessage: 'Failed to load customers: $e'));
    }
  }

  Future<void> _onSearchCustomers(SearchCustomersEvent event, Emitter<CustomerListState> emit) async {
    emit(state.copyWith(searchQuery: event.query, status: CustomerListStatus.loading, clearError: true));
    try {
      final customers = await repository.getCustomers(
        searchQuery: event.query.trim().isEmpty ? null : event.query.trim(),
      );
      emit(state.copyWith(status: CustomerListStatus.success, customers: customers));
    } catch (e) {
      emit(state.copyWith(status: CustomerListStatus.failure, errorMessage: 'Failed to search customers: $e'));
    }
  }
}
