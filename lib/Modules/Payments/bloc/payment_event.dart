import 'package:equatable/equatable.dart';
import '../data/model/payment_model.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class InitializePaymentsEvent extends PaymentEvent {
  const InitializePaymentsEvent();
}

class FilterPaymentsByMethodEvent extends PaymentEvent {
  final PaymentMethod? method;

  const FilterPaymentsByMethodEvent(this.method);

  @override
  List<Object?> get props => [method];
}

class SubmitRecordPaymentEvent extends PaymentEvent {
  final int invoiceId;
  final double amount;
  final PaymentMethod method;
  final DateTime paymentDate;
  final String? transactionId;
  final String? note;

  const SubmitRecordPaymentEvent({
    required this.invoiceId,
    required this.amount,
    required this.method,
    required this.paymentDate,
    this.transactionId,
    this.note,
  });

  @override
  List<Object?> get props => [invoiceId, amount, method, paymentDate, transactionId, note];
}

class ClearPaymentFeedbackEvent extends PaymentEvent {
  const ClearPaymentFeedbackEvent();
}
