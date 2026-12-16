import 'package:equatable/equatable.dart';
import '../data/model/template_config_model.dart';

abstract class TemplateEvent extends Equatable {
  const TemplateEvent();

  @override
  List<Object?> get props => [];
}

class InitializeTemplateEvent extends TemplateEvent {
  final int? invoiceId;

  const InitializeTemplateEvent({this.invoiceId});

  @override
  List<Object?> get props => [invoiceId];
}

class SelectTemplateStyleEvent extends TemplateEvent {
  final String templateId;

  const SelectTemplateStyleEvent(this.templateId);

  @override
  List<Object?> get props => [templateId];
}

class SelectTemplateColorEvent extends TemplateEvent {
  final int primaryColorHex;

  const SelectTemplateColorEvent(this.primaryColorHex);

  @override
  List<Object?> get props => [primaryColorHex];
}

class UpdateTemplateConfigEvent extends TemplateEvent {
  final TemplateConfigModel config;

  const UpdateTemplateConfigEvent(this.config);

  @override
  List<Object?> get props => [config];
}

class SaveTemplateConfigEvent extends TemplateEvent {
  const SaveTemplateConfigEvent();
}

class ClearTemplateNavigationEvent extends TemplateEvent {
  const ClearTemplateNavigationEvent();
}
