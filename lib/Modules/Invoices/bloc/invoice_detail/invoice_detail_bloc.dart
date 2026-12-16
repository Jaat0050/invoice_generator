import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppData/local/constants.dart';
import '../../data/repo/invoice_repository.dart';
import 'invoice_detail_event.dart';
import 'invoice_detail_state.dart';

class InvoiceDetailBloc extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  final InvoiceRepository repository;

  InvoiceDetailBloc({required this.repository}) : super(const InvoiceDetailState()) {
    on<LoadInvoiceDetailEvent>(_onLoadDetail);
    on<DeleteDetailInvoiceEvent>(_onDelete);
    on<ClearInvoiceDetailFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onLoadDetail(LoadInvoiceDetailEvent event, Emitter<InvoiceDetailState> emit) async {
    emit(state.copyWith(status: InvoiceDetailStatus.loading, clearError: true));
    try {
      final invoice = await repository.getInvoiceById(event.invoiceId);
      emit(state.copyWith(status: InvoiceDetailStatus.success, invoice: invoice));
    } catch (e) {
      emit(state.copyWith(status: InvoiceDetailStatus.failure, errorMessage: 'Failed to load invoice: $e'));
    }
  }

  Future<void> _onDelete(DeleteDetailInvoiceEvent event, Emitter<InvoiceDetailState> emit) async {
    emit(state.copyWith(status: InvoiceDetailStatus.buttonLoading, clearError: true));
    try {
      await repository.deleteInvoice(event.invoiceId);
      constant.isHomeChanged = true;
      constant.isInvoicesChanged = true;
      constant.isCustomersChanged = true;
      emit(state.copyWith(status: InvoiceDetailStatus.deleted));
    } catch (e) {
      emit(state.copyWith(status: InvoiceDetailStatus.failure, errorMessage: 'Error deleting invoice: $e'));
    }
  }

  void _onClearFeedback(ClearInvoiceDetailFeedbackEvent event, Emitter<InvoiceDetailState> emit) {
    emit(state.copyWith(status: InvoiceDetailStatus.success, clearError: true));
  }
}
