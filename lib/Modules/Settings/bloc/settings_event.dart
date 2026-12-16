import 'package:equatable/equatable.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../data/model/app_settings_model.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class InitializeSettingsEvent extends SettingsEvent {
  const InitializeSettingsEvent();
}

class RefreshSettingsEvent extends SettingsEvent {
  const RefreshSettingsEvent();
}

class SaveBusinessProfileEvent extends SettingsEvent {
  final BusinessModel business;
  final String? successMessage;

  const SaveBusinessProfileEvent(this.business, {this.successMessage});

  @override
  List<Object?> get props => [business, successMessage];
}

class SaveAppSettingsEvent extends SettingsEvent {
  final AppSettingsState appSettings;

  const SaveAppSettingsEvent(this.appSettings);

  @override
  List<Object?> get props => [appSettings];
}

class ClearSettingsFeedbackEvent extends SettingsEvent {
  const ClearSettingsFeedbackEvent();
}
