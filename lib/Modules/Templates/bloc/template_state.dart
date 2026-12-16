import 'package:equatable/equatable.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../Invoices/data/model/invoice_model.dart';
import '../data/model/template_config_model.dart';

enum TemplateStatus { initial, loading, buttonLoading, success, failure }

enum TemplateNavigation { none, savedAndPop }

class TemplateState extends Equatable {
  final TemplateStatus status;
  final TemplateNavigation navigation;
  final TemplateConfigModel config;
  final BusinessModel? business;
  final InvoiceModel? invoice;
  final String? errorMessage;

  const TemplateState({
    this.status = TemplateStatus.initial,
    this.navigation = TemplateNavigation.none,
    this.config = const TemplateConfigModel(),
    this.business,
    this.invoice,
    this.errorMessage,
  });

  bool get isLoading => status == TemplateStatus.loading;
  bool get isButtonLoading => status == TemplateStatus.buttonLoading;

  TemplateState copyWith({
    TemplateStatus? status,
    TemplateNavigation? navigation,
    TemplateConfigModel? config,
    BusinessModel? business,
    InvoiceModel? invoice,
    String? errorMessage,
    bool clearNavigation = false,
    bool clearErrorMessage = false,
  }) {
    return TemplateState(
      status: status ?? this.status,
      navigation: clearNavigation ? TemplateNavigation.none : (navigation ?? this.navigation),
      config: config ?? this.config,
      business: business ?? this.business,
      invoice: invoice ?? this.invoice,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, navigation, config, business, invoice, errorMessage];
}
