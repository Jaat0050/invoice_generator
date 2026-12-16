import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/payment_repository.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository repository;

  PaymentBloc({required this.repository}) : super(const PaymentState()) {
    on<InitializePaymentsEvent>(_onLoad);
    on<FilterPaymentsByMethodEvent>(_onFilter);
    on<SubmitRecordPaymentEvent>(_onSubmitRecordPayment);
    on<ClearPaymentFeedbackEvent>(
      (e, emit) => emit(state.copyWith(clearUpdatedInvoice: true, clearErrorMessage: true)),
    );
  }

  Future<void> _onLoad(InitializePaymentsEvent event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: PaymentStatus.loading, clearErrorMessage: true));
    try {
      final list = await repository.getPaymentHistory(methodFilter: state.methodFilter);
      emit(state.copyWith(status: PaymentStatus.success, history: list));
    } catch (e) {
      emit(state.copyWith(status: PaymentStatus.failure, errorMessage: 'Error loading payments: $e'));
    }
  }

  Future<void> _onFilter(FilterPaymentsByMethodEvent event, Emitter<PaymentState> emit) async {
    emit(
      state.copyWith(
        status: PaymentStatus.loading,
        methodFilter: event.method,
        clearMethodFilter: event.method == null,
        clearErrorMessage: true,
      ),
    );
    try {
      final list = await repository.getPaymentHistory(methodFilter: event.method);
      emit(state.copyWith(status: PaymentStatus.success, history: list));
    } catch (e) {
      emit(state.copyWith(status: PaymentStatus.failure, errorMessage: 'Error filtering payments: $e'));
    }
  }

  Future<void> _onSubmitRecordPayment(SubmitRecordPaymentEvent event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: PaymentStatus.buttonLoading, clearErrorMessage: true, clearUpdatedInvoice: true));
    try {
      final updated = await repository.recordPayment(
        invoiceId: event.invoiceId,
        amount: event.amount,
        method: event.method,
        paymentDate: event.paymentDate,
        transactionId: event.transactionId,
        note: event.note,
      );
      emit(state.copyWith(status: PaymentStatus.success, updatedInvoice: updated));
    } catch (e) {
      emit(state.copyWith(status: PaymentStatus.failure, errorMessage: 'Failed to record payment: $e'));
    }
  }
}
