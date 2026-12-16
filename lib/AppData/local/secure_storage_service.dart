import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'shared_pref_helper.dart';

class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  SecureStorageService([FlutterSecureStorage? secureStorage])
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'auth_jwt_token';
  static const String _refreshTokenKey = 'auth_refresh_token';

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _secureStorage.write(key: _tokenKey, value: accessToken);
    if (refreshToken != null) {
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }
    await SharedPreferencesHelper.init();
    SharedPreferencesHelper.setUserToken(token: accessToken);
    SharedPreferencesHelper.setIsLoggedIn(loggedIn: true);
  }

  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: _tokenKey);
  }

  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: _refreshTokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    await SharedPreferencesHelper.clearSharedPreferences();
  }
}
