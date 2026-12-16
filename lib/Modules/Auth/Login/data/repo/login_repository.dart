import 'package:flutter/material.dart';
import '../../../../../AppData/local/constants.dart';
import '../../../../../AppData/local/secure_storage_service.dart';
import '../../../../../AppData/local/shared_pref_helper.dart';
import '../../../../../AppData/remote/supabase_config.dart';
import '../../../../../AppData/userData/model/user_data_model.dart';
import '../../../../../AppData/userData/repo/get_user_data.dart';
import '../../../../../AppServices/navigation_service.dart';
import '../model/login_model.dart';

class LoginRepository {
  final SecureStorageService _storage = SecureStorageService();

  BuildContext? get context => NavigationService().navigatorKey.currentContext;

  Future<LoginResult> login({required String email, required String password}) async {
    final sb = SupabaseConfig.client;
    if (sb == null) {
      throw Exception('Supabase client is not initialized or configured.');
    }

    try {
      final res = await sb.auth.signInWithPassword(email: email, password: password);
      final user = res.user;
      if (user == null) {
        throw Exception('User authentication failed: No user record returned');
      }

      Map<String, dynamic>? businessRow;
      try {
        businessRow = await sb
            .from('businesses')
            .select('is_active, is_deleted')
            .eq('user_id', user.id)
            .maybeSingle();
      } catch (e) {
        debugPrint('Notice querying user status: $e');
      }

      final userMeta = user.userMetadata ?? {};
      final bool isActive = (businessRow?['is_active'] as bool?) ?? (userMeta['is_active'] as bool?) ?? true;
      final bool isDeleted = (businessRow?['is_deleted'] as bool?) ?? (userMeta['is_deleted'] as bool?) ?? false;

      if (isDeleted) {
        await sb.auth.signOut();
        await _storage.clearAll();
        constant.resetSession();
        throw Exception('This account has been deleted. Please contact support.');
      }

      if (!isActive) {
        await sb.auth.signOut();
        await _storage.clearAll();
        constant.resetSession();
        throw Exception('This account is deactivated. Please contact support.');
      }

      final userModel = UserDataModel(
        id: user.id.hashCode,
        name: (userMeta['name'] as String?) ?? user.email?.split('@').first ?? 'Owner',
        email: user.email ?? email,
        phone: (userMeta['phone'] as String?) ?? '',
        role: 'owner',
        isActive: isActive,
        isDeleted: isDeleted,
      );

      final accessToken = res.session?.accessToken ?? 'sb_token';
      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: res.session?.refreshToken,
      );
      await SharedPreferencesHelper.setActiveBusinessId(1);

      constant.userToken = accessToken;
      constant.userId = user.id;
      constant.userName = userModel.name;
      constant.userEmail = userModel.email;
      constant.isLoggedIn = true;

      await getUserData.getActiveBusiness();
      return LoginResult(success: true, user: userModel);
    } catch (e) {
      debugPrint('Supabase login error: $e');
      rethrow;
    }
  }
}
