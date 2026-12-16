import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHelper {
  static final SharedPreferencesHelper _instance = SharedPreferencesHelper._ctor();
  factory SharedPreferencesHelper() => _instance;
  SharedPreferencesHelper._ctor();

  static SharedPreferences? _prefs;

  static const String userTokenKey = 'USERTOKEN';
  static const String userIdKey = 'USERID';
  static const String userNameKey = 'USERNAME';
  static const String userEmailKey = 'USEREMAIL';
  static const String userProfilePicKey = 'USERPROFILEPIC';
  static const String isLoggedInKey = 'ISLOGGEDIN';
  static const String activeBusinessIdKey = 'active_business_id';
  static const String businessProfileKey = 'active_business_profile_json';
  static const String appSettingsKey = 'app_settings_json';
  static const String templateConfigKey = 'template_config_json';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  static void setUserId({required String id}) => _prefs?.setString(userIdKey, id);
  static String getUserId() => _prefs?.getString(userIdKey) ?? '';

  static void setUserToken({required String token}) => _prefs?.setString(userTokenKey, token);
  static String getUserToken() => _prefs?.getString(userTokenKey) ?? '';

  static void setUserName({required String name}) => _prefs?.setString(userNameKey, name);
  static String getUserName() => _prefs?.getString(userNameKey) ?? '';

  static void setUserEmail({required String email}) => _prefs?.setString(userEmailKey, email);
  static String getUserEmail() => _prefs?.getString(userEmailKey) ?? '';

  static void setUserProfilePic({required String link}) => _prefs?.setString(userProfilePicKey, link);
  static String getUserProfilePic() => _prefs?.getString(userProfilePicKey) ?? '';

  static void setIsLoggedIn({required bool loggedIn}) => _prefs?.setBool(isLoggedInKey, loggedIn);
  static bool getIsLoggedIn() => _prefs?.getBool(isLoggedInKey) ?? false;

  static Future<void> setActiveBusinessId(int businessId) async {
    final prefs = await _ensurePrefs();
    await prefs.setInt(activeBusinessIdKey, businessId);
  }

  static Future<int?> getActiveBusinessId() async {
    final prefs = await _ensurePrefs();
    return prefs.getInt(activeBusinessIdKey);
  }

  static Future<void> saveBusinessProfileJson(String jsonStr, {String? userId}) async {
    final prefs = await _ensurePrefs();
    if (userId != null && userId.isNotEmpty) {
      await prefs.setString('business_profile_$userId', jsonStr);
    }
    await prefs.setString(businessProfileKey, jsonStr);
  }

  static Future<String?> getBusinessProfileJson({String? userId}) async {
    final prefs = await _ensurePrefs();
    if (userId != null && userId.isNotEmpty) {
      final userSpecific = prefs.getString('business_profile_$userId');
      if (userSpecific != null && userSpecific.isNotEmpty) return userSpecific;
    }
    return prefs.getString(businessProfileKey);
  }

  static Future<void> saveAppSettingsJson(String jsonStr) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(appSettingsKey, jsonStr);
  }

  static Future<String?> getAppSettingsJson() async {
    final prefs = await _ensurePrefs();
    return prefs.getString(appSettingsKey);
  }

  static Future<void> saveTemplateConfigJson(String jsonStr) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(templateConfigKey, jsonStr);
  }

  static Future<String?> getTemplateConfigJson() async {
    final prefs = await _ensurePrefs();
    return prefs.getString(templateConfigKey);
  }

  static Future<void> clearSharedPreferences() async {
    final prefs = await _ensurePrefs();
    await prefs.clear();
  }
}
