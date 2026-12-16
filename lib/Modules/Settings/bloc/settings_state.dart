import 'package:equatable/equatable.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../data/model/app_settings_model.dart';

enum SettingsStatus { initial, loading, buttonLoading, ready, saved, failure }

class SettingsState extends Equatable {
  final SettingsStatus status;
  final BusinessModel? business;
  final AppSettingsState appSettings;
  final String? successMessage;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.business,
    this.appSettings = const AppSettingsState(),
    this.successMessage,
    this.errorMessage,
  });

  bool get isLoading => status == SettingsStatus.loading;
  bool get isButtonLoading => status == SettingsStatus.buttonLoading;

  SettingsState copyWith({
    SettingsStatus? status,
    BusinessModel? business,
    AppSettingsState? appSettings,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      business: business ?? this.business,
      appSettings: appSettings ?? this.appSettings,
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, business, appSettings, successMessage, errorMessage];
}
