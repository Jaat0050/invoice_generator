import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppData/local/constants.dart';
import '../../data/model/invoice_model.dart';
import '../../data/repo/invoice_repository.dart';
import 'invoice_list_event.dart';
import 'invoice_list_state.dart';

class InvoiceListBloc extends Bloc<InvoiceListEvent, InvoiceListState> {
  final InvoiceRepository repository;

  InvoiceListBloc({required this.repository}) : super(const InvoiceListState()) {
    on<InitializeInvoicesEvent>(_onInitialize);
    on<ChangeInvoiceFilterEvent>(_onChangeFilter);
    on<SearchInvoicesEvent>(_onSearch);
    on<DeleteInvoiceEvent>(_onDeleteInvoice);
    on<RefreshInvoicesEvent>(_onRefresh);
    on<ClearInvoiceListFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onInitialize(InitializeInvoicesEvent event, Emitter<InvoiceListState> emit) async {
    emit(
      state.copyWith(
        selectedFilter: event.initialFilter,
        clearFilter: event.initialFilter == null,
      ),
    );
    await _fetchInvoices(emit, filter: event.initialFilter);
  }

  Future<void> _onChangeFilter(ChangeInvoiceFilterEvent event, Emitter<InvoiceListState> emit) async {
    emit(
      state.copyWith(
        selectedFilter: event.filter,
        clearFilter: event.filter == null,
      ),
    );
    await _fetchInvoices(emit, filter: event.filter);
  }

  void _onSearch(SearchInvoicesEvent event, Emitter<InvoiceListState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onRefresh(RefreshInvoicesEvent event, Emitter<InvoiceListState> emit) async {
    await _fetchInvoices(emit, filter: state.selectedFilter);
  }

  Future<void> _fetchInvoices(Emitter<InvoiceListState> emit, {InvoiceStatus? filter}) async {
    emit(state.copyWith(status: InvoiceListStatus.loading, clearError: true));
    try {
      final invoices = await repository.getInvoices(filterStatus: filter);
      emit(state.copyWith(status: InvoiceListStatus.success, allInvoices: invoices));
    } catch (e) {
      emit(state.copyWith(status: InvoiceListStatus.failure, errorMessage: 'Failed to load invoices: $e'));
    }
  }

  Future<void> _onDeleteInvoice(DeleteInvoiceEvent event, Emitter<InvoiceListState> emit) async {
    try {
      await repository.deleteInvoice(event.invoiceId);
      constant.isHomeChanged = true;
      constant.isInvoicesChanged = true;
      constant.isCustomersChanged = true;
      final invoices = await repository.getInvoices(filterStatus: state.selectedFilter);
      emit(
        state.copyWith(
          status: InvoiceListStatus.success,
          allInvoices: invoices,
          successMessage: 'Invoice deleted.',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Error deleting invoice: $e'));
    }
  }

  void _onClearFeedback(ClearInvoiceListFeedbackEvent event, Emitter<InvoiceListState> emit) {
    emit(state.copyWith(clearSuccess: true, clearError: true));
  }
}
