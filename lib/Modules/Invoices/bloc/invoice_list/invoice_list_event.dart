import 'package:equatable/equatable.dart';
import '../../data/model/invoice_model.dart';

abstract class InvoiceListEvent extends Equatable {
  const InvoiceListEvent();

  @override
  List<Object?> get props => [];
}

class InitializeInvoicesEvent extends InvoiceListEvent {
  final InvoiceStatus? initialFilter;

  const InitializeInvoicesEvent({this.initialFilter});

  @override
  List<Object?> get props => [initialFilter];
}

class ChangeInvoiceFilterEvent extends InvoiceListEvent {
  final InvoiceStatus? filter;

  const ChangeInvoiceFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class SearchInvoicesEvent extends InvoiceListEvent {
  final String query;

  const SearchInvoicesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class DeleteInvoiceEvent extends InvoiceListEvent {
  final int invoiceId;

  const DeleteInvoiceEvent(this.invoiceId);

  @override
  List<Object?> get props => [invoiceId];
}

class RefreshInvoicesEvent extends InvoiceListEvent {
  const RefreshInvoicesEvent();
}

class ClearInvoiceListFeedbackEvent extends InvoiceListEvent {
  const ClearInvoiceListFeedbackEvent();
}
