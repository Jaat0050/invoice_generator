import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppData/local/constants.dart';
import '../../data/repo/customer_repository.dart';
import 'customer_form_event.dart';
import 'customer_form_state.dart';

class CustomerFormBloc extends Bloc<CustomerFormEvent, CustomerFormState> {
  final CustomerRepository repository;

  CustomerFormBloc({required this.repository}) : super(const CustomerFormState()) {
    on<SaveCustomerEvent>(_onSaveCustomer);
    on<ClearCustomerFormFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onSaveCustomer(SaveCustomerEvent event, Emitter<CustomerFormState> emit) async {
    emit(state.copyWith(status: CustomerFormStatus.buttonLoading, clearError: true));
    try {
      final saved = event.isEdit
          ? await repository.updateCustomer(event.customer)
          : await repository.addCustomer(event.customer);
      constant.isCustomersChanged = true;
      emit(state.copyWith(status: CustomerFormStatus.success, savedCustomer: saved));
    } catch (e) {
      emit(state.copyWith(status: CustomerFormStatus.failure, errorMessage: 'Error saving customer: $e'));
    }
  }

  void _onClearFeedback(ClearCustomerFormFeedbackEvent event, Emitter<CustomerFormState> emit) {
    emit(state.copyWith(status: CustomerFormStatus.initial, clearError: true));
  }
}
