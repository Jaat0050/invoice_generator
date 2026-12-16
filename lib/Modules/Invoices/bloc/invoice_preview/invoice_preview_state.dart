import 'package:equatable/equatable.dart';
import '../../../../AppData/userData/model/user_data_model.dart';
import '../../../Templates/data/model/template_config_model.dart';
import '../../data/model/invoice_model.dart';

enum InvoicePreviewStatus { initial, loading, success, failure }

class InvoicePreviewState extends Equatable {
  final InvoicePreviewStatus status;
  final InvoiceModel? invoice;
  final BusinessModel? business;
  final TemplateConfigModel templateConfig;
  final String? errorMessage;

  const InvoicePreviewState({
    this.status = InvoicePreviewStatus.initial,
    this.invoice,
    this.business,
    this.templateConfig = const TemplateConfigModel(),
    this.errorMessage,
  });

  bool get isLoading => status == InvoicePreviewStatus.loading;

  InvoicePreviewState copyWith({
    InvoicePreviewStatus? status,
    InvoiceModel? invoice,
    BusinessModel? business,
    TemplateConfigModel? templateConfig,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvoicePreviewState(
      status: status ?? this.status,
      invoice: invoice ?? this.invoice,
      business: business ?? this.business,
      templateConfig: templateConfig ?? this.templateConfig,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, invoice, business, templateConfig, errorMessage];
}
