import 'package:equatable/equatable.dart';
import '../../../Templates/data/model/template_config_model.dart';

abstract class InvoicePreviewEvent extends Equatable {
  const InvoicePreviewEvent();

  @override
  List<Object?> get props => [];
}

class InitializePreviewEvent extends InvoicePreviewEvent {
  final int invoiceId;

  const InitializePreviewEvent(this.invoiceId);

  @override
  List<Object?> get props => [invoiceId];
}

class UpdatePreviewTemplateConfigEvent extends InvoicePreviewEvent {
  final TemplateConfigModel config;

  const UpdatePreviewTemplateConfigEvent(this.config);

  @override
  List<Object?> get props => [config];
}
