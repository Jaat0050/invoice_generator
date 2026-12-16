import 'dart:convert';
import '../../../../AppData/local/shared_pref_helper.dart';
import '../../../../AppData/userData/model/user_data_model.dart';
import '../../../../AppData/userData/repo/get_user_data.dart';
import '../model/app_settings_model.dart';

class SettingsRepository {
  Future<BusinessModel> getBusiness() => getUserData.getActiveBusiness();

  Future<BusinessModel> updateBusiness(BusinessModel updated) => getUserData.updateBusiness(updated);

  Future<AppSettingsState> loadAppSettings() async {
    try {
      final raw = await SharedPreferencesHelper.getAppSettingsJson();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return AppSettingsState.fromJson(decoded);
        }
      }
    } catch (_) {}
    return const AppSettingsState();
  }

  Future<AppSettingsState> saveAppSettings(AppSettingsState settings) async {
    try {
      await SharedPreferencesHelper.saveAppSettingsJson(jsonEncode(settings.toJson()));
    } catch (_) {}
    return settings;
  }
}
