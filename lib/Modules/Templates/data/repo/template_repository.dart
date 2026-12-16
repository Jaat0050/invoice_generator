import 'dart:convert';
import '../../../../AppData/local/shared_pref_helper.dart';
import '../model/template_config_model.dart';

class TemplateRepository {
  static final TemplateRepository _instance = TemplateRepository._internal();
  factory TemplateRepository() => _instance;
  TemplateRepository._internal();

  TemplateConfigModel _cached = const TemplateConfigModel();

  TemplateConfigModel get currentConfig => _cached;

  Future<TemplateConfigModel> loadConfig() async {
    try {
      final raw = await SharedPreferencesHelper.getTemplateConfigJson();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          _cached = TemplateConfigModel.fromJson(decoded);
        }
      }
    } catch (_) {}
    return _cached;
  }

  Future<TemplateConfigModel> saveConfig(TemplateConfigModel config) async {
    _cached = config;
    try {
      await SharedPreferencesHelper.saveTemplateConfigJson(jsonEncode(config.toJson()));
    } catch (_) {}
    return _cached;
  }
}

final TemplateRepository templateRepository = TemplateRepository();
