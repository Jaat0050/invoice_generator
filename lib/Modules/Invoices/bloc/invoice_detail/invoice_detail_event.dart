import 'package:equatable/equatable.dart';

abstract class InvoiceDetailEvent extends Equatable {
  const InvoiceDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadInvoiceDetailEvent extends InvoiceDetailEvent {
  final int invoiceId;

  const LoadInvoiceDetailEvent(this.invoiceId);

  @override
  List<Object?> get props => [invoiceId];
}

class DeleteDetailInvoiceEvent extends InvoiceDetailEvent {
  final int invoiceId;

  const DeleteDetailInvoiceEvent(this.invoiceId);

  @override
  List<Object?> get props => [invoiceId];
}

class ClearInvoiceDetailFeedbackEvent extends InvoiceDetailEvent {
  const ClearInvoiceDetailFeedbackEvent();
}
