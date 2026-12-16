import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Invoices/data/repo/invoice_repository.dart';
import '../../data/repo/customer_repository.dart';
import 'customer_detail_event.dart';
import 'customer_detail_state.dart';

class CustomerDetailBloc extends Bloc<CustomerDetailEvent, CustomerDetailState> {
  final CustomerRepository repository;
  final InvoiceRepository invoiceRepository;

  CustomerDetailBloc({
    required this.repository,
    InvoiceRepository? invoiceRepository,
  })  : invoiceRepository = invoiceRepository ?? InvoiceRepository(),
        super(const CustomerDetailState()) {
    on<LoadCustomerDetailEvent>(_onLoadDetail);
  }

  Future<void> _onLoadDetail(LoadCustomerDetailEvent event, Emitter<CustomerDetailState> emit) async {
    emit(state.copyWith(status: CustomerDetailStatus.loading, clearError: true));
    try {
      final customer = await repository.getCustomerById(event.customerId);
      final allInvoices = await invoiceRepository.getInvoices();
      final customerInvoices = allInvoices.where((inv) => inv.customer.id == event.customerId).toList();
      emit(
        state.copyWith(
          status: CustomerDetailStatus.success,
          customer: customer,
          invoices: customerInvoices,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CustomerDetailStatus.failure,
          errorMessage: 'Failed to load customer ledger: $e',
        ),
      );
    }
  }
}
