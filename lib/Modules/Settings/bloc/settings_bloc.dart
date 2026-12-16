import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/local/constants.dart';
import '../data/repo/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository repository;

  SettingsBloc({required this.repository}) : super(const SettingsState()) {
    on<InitializeSettingsEvent>(_onLoad);
    on<RefreshSettingsEvent>(_onLoad);
    on<SaveBusinessProfileEvent>(_onSaveBusiness);
    on<SaveAppSettingsEvent>(_onSaveAppSettings);
    on<ClearSettingsFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onLoad(SettingsEvent event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(status: SettingsStatus.loading, clearError: true));
    try {
      final business = await repository.getBusiness();
      final appSettings = await repository.loadAppSettings();
      emit(
        state.copyWith(
          status: SettingsStatus.ready,
          business: business,
          appSettings: appSettings,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: SettingsStatus.failure, errorMessage: 'Error loading settings: $e'));
    }
  }

  Future<void> _onSaveBusiness(SaveBusinessProfileEvent event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(status: SettingsStatus.buttonLoading, clearError: true, clearSuccess: true));
    try {
      final updated = await repository.updateBusiness(event.business);
      constant.isBusinessChanged = true;
      constant.isHomeChanged = true;
      emit(
        state.copyWith(
          status: SettingsStatus.saved,
          business: updated,
          successMessage: event.successMessage ?? 'Business profile saved successfully!',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: SettingsStatus.failure, errorMessage: 'Error saving settings: $e'));
    }
  }

  Future<void> _onSaveAppSettings(SaveAppSettingsEvent event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(status: SettingsStatus.buttonLoading, clearError: true, clearSuccess: true));
    try {
      final saved = await repository.saveAppSettings(event.appSettings);
      emit(
        state.copyWith(
          status: SettingsStatus.saved,
          appSettings: saved,
          successMessage: 'Settings saved successfully!',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: SettingsStatus.failure, errorMessage: 'Error saving app settings: $e'));
    }
  }

  void _onClearFeedback(ClearSettingsFeedbackEvent event, Emitter<SettingsState> emit) {
    emit(state.copyWith(status: SettingsStatus.ready, clearSuccess: true, clearError: true));
  }
}
