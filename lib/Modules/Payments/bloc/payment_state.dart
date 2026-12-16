import 'package:equatable/equatable.dart';
import '../../Invoices/data/model/invoice_model.dart';
import '../data/model/payment_model.dart';
import '../data/repo/payment_repository.dart';

enum PaymentStatus { initial, loading, buttonLoading, success, failure }

class PaymentState extends Equatable {
  final PaymentStatus status;
  final PaymentMethod? methodFilter;
  final List<PaymentRecordItem> history;
  final InvoiceModel? updatedInvoice;
  final String? errorMessage;

  const PaymentState({
    this.status = PaymentStatus.initial,
    this.methodFilter,
    this.history = const [],
    this.updatedInvoice,
    this.errorMessage,
  });

  bool get isLoading => status == PaymentStatus.loading;
  bool get isButtonLoading => status == PaymentStatus.buttonLoading;

  PaymentState copyWith({
    PaymentStatus? status,
    PaymentMethod? methodFilter,
    bool clearMethodFilter = false,
    List<PaymentRecordItem>? history,
    InvoiceModel? updatedInvoice,
    bool clearUpdatedInvoice = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return PaymentState(
      status: status ?? this.status,
      methodFilter: clearMethodFilter ? null : (methodFilter ?? this.methodFilter),
      history: history ?? this.history,
      updatedInvoice: clearUpdatedInvoice ? null : (updatedInvoice ?? this.updatedInvoice),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, methodFilter, history, updatedInvoice, errorMessage];
}
