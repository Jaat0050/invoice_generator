import 'supabase_config.dart';

class UrlControllers {
  static List<String> url = [
    '${SupabaseConfig.supabaseUrl}/rest/v1/', // PROD
    '${SupabaseConfig.supabaseUrl}/rest/v1/', // UAT
  ];

  static int selectedUrlIndex = 0;
  static bool get isUAT => selectedUrlIndex == 1;

  // Auth & REST endpoints (fallback/reference)
  String loginURL = '${SupabaseConfig.supabaseUrl}/auth/v1/token?grant_type=password';
  String registerURL = '${SupabaseConfig.supabaseUrl}/auth/v1/signup';
  String logoutURL = '${SupabaseConfig.supabaseUrl}/auth/v1/logout';
  String myAccountApiURL = '${url[selectedUrlIndex]}businesses';
}

UrlControllers urlController = UrlControllers();
