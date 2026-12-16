import 'package:equatable/equatable.dart';
import '../../data/model/invoice_model.dart';

enum InvoiceDetailStatus { initial, loading, buttonLoading, success, failure, deleted }

class InvoiceDetailState extends Equatable {
  final InvoiceDetailStatus status;
  final InvoiceModel? invoice;
  final String? errorMessage;

  const InvoiceDetailState({
    this.status = InvoiceDetailStatus.initial,
    this.invoice,
    this.errorMessage,
  });

  bool get isLoading => status == InvoiceDetailStatus.loading;
  bool get isButtonLoading => status == InvoiceDetailStatus.buttonLoading;

  InvoiceDetailState copyWith({
    InvoiceDetailStatus? status,
    InvoiceModel? invoice,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvoiceDetailState(
      status: status ?? this.status,
      invoice: invoice ?? this.invoice,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, invoice, errorMessage];
}
