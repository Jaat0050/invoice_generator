import 'package:equatable/equatable.dart';
import '../../data/model/invoice_model.dart';

abstract class CreateInvoiceEvent extends Equatable {
  const CreateInvoiceEvent();

  @override
  List<Object?> get props => [];
}

class InitializeCreateInvoiceEvent extends CreateInvoiceEvent {
  const InitializeCreateInvoiceEvent();
}

class RefreshCustomersAndItemsEvent extends CreateInvoiceEvent {
  const RefreshCustomersAndItemsEvent();
}

class UpdateBusinessSignatureEvent extends CreateInvoiceEvent {
  final String signatureUrl;

  const UpdateBusinessSignatureEvent(this.signatureUrl);

  @override
  List<Object?> get props => [signatureUrl];
}

class GenerateInvoiceEvent extends CreateInvoiceEvent {
  final InvoiceModel invoice;

  const GenerateInvoiceEvent(this.invoice);

  @override
  List<Object?> get props => [invoice];
}

class ClearCreateInvoiceFeedbackEvent extends CreateInvoiceEvent {
  const ClearCreateInvoiceFeedbackEvent();
}
