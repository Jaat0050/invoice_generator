import 'package:equatable/equatable.dart';
import '../../../../AppData/userData/model/user_data_model.dart';
import '../../../Customers/data/model/customer_model.dart';
import '../../../Items/data/model/item_model.dart';
import '../../../Settings/data/model/app_settings_model.dart';
import '../../../Templates/data/model/template_config_model.dart';
import '../../data/model/invoice_model.dart';

enum CreateInvoiceStatus { initial, loading, buttonLoading, ready, created, failure }

class CreateInvoiceState extends Equatable {
  final CreateInvoiceStatus status;
  final BusinessModel? business;
  final List<CustomerModel> customers;
  final List<ItemModel> items;
  final AppSettingsState appSettings;
  final TemplateConfigModel templateConfig;
  final InvoiceModel? createdInvoice;
  final String? errorMessage;

  const CreateInvoiceState({
    this.status = CreateInvoiceStatus.initial,
    this.business,
    this.customers = const [],
    this.items = const [],
    this.appSettings = const AppSettingsState(),
    this.templateConfig = const TemplateConfigModel(),
    this.createdInvoice,
    this.errorMessage,
  });

  bool get isLoading => status == CreateInvoiceStatus.loading;
  bool get isButtonLoading => status == CreateInvoiceStatus.buttonLoading;

  CreateInvoiceState copyWith({
    CreateInvoiceStatus? status,
    BusinessModel? business,
    List<CustomerModel>? customers,
    List<ItemModel>? items,
    AppSettingsState? appSettings,
    TemplateConfigModel? templateConfig,
    InvoiceModel? createdInvoice,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreateInvoiceState(
      status: status ?? this.status,
      business: business ?? this.business,
      customers: customers ?? this.customers,
      items: items ?? this.items,
      appSettings: appSettings ?? this.appSettings,
      templateConfig: templateConfig ?? this.templateConfig,
      createdInvoice: createdInvoice ?? this.createdInvoice,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        business,
        customers,
        items,
        appSettings,
        templateConfig,
        createdInvoice,
        errorMessage,
      ];
}
