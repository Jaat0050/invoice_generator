import 'package:equatable/equatable.dart';
import '../../data/model/invoice_model.dart';

enum InvoiceListStatus { initial, loading, success, failure }

class InvoiceListState extends Equatable {
  final InvoiceListStatus status;
  final List<InvoiceModel> allInvoices;
  final InvoiceStatus? selectedFilter;
  final String searchQuery;
  final String? successMessage;
  final String? errorMessage;

  const InvoiceListState({
    this.status = InvoiceListStatus.initial,
    this.allInvoices = const [],
    this.selectedFilter,
    this.searchQuery = '',
    this.successMessage,
    this.errorMessage,
  });

  bool get isLoading => status == InvoiceListStatus.loading;

  List<InvoiceModel> get filteredInvoices {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return allInvoices;
    return allInvoices.where((inv) {
      final customerName = inv.customer.name.toLowerCase();
      final companyName = (inv.customer.companyName ?? '').toLowerCase();
      final number = inv.invoiceNumber.toLowerCase();
      return customerName.contains(q) || companyName.contains(q) || number.contains(q);
    }).toList();
  }

  InvoiceListState copyWith({
    InvoiceListStatus? status,
    List<InvoiceModel>? allInvoices,
    InvoiceStatus? selectedFilter,
    bool clearFilter = false,
    String? searchQuery,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvoiceListState(
      status: status ?? this.status,
      allInvoices: allInvoices ?? this.allInvoices,
      selectedFilter: clearFilter ? null : (selectedFilter ?? this.selectedFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        allInvoices,
        selectedFilter,
        searchQuery,
        successMessage,
        errorMessage,
      ];
}
