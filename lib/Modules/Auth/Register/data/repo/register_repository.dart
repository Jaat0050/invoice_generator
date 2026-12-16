import 'package:flutter/foundation.dart';
import '../../../../../AppData/local/constants.dart';
import '../../../../../AppData/local/secure_storage_service.dart';
import '../../../../../AppData/local/shared_pref_helper.dart';
import '../../../../../AppData/remote/supabase_config.dart';
import '../../../../../AppData/userData/model/user_data_model.dart';
import '../../../../../AppData/userData/repo/get_user_data.dart';
import '../model/register_model.dart';

class RegisterRepository {
  final SecureStorageService _storage = SecureStorageService();

  Future<RegisterResult> register({
    required String name,
    required String email,
    required String password,
    required String businessName,
    required String phone,
    required String state,
    required String stateCode,
  }) async {
    final sb = SupabaseConfig.client;
    if (sb == null) {
      throw Exception('Supabase client is not initialized or configured.');
    }

    try {
      final res = await sb.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone': phone,
          'business_name': businessName,
          'state': state,
          'state_code': stateCode,
          'is_active': true,
          'is_deleted': false,
        },
      );

      final user = res.user;
      if (user == null) {
        throw Exception('Registration completed but user object was not returned. Please verify your email.');
      }

      final newUser = UserDataModel(
        id: user.id.hashCode,
        name: name,
        email: email,
        phone: phone,
        role: 'owner',
        isActive: true,
        isDeleted: false,
      );

      final hasActiveSession = res.session != null;
      if (hasActiveSession) {
        try {
          await sb.from('businesses').upsert({
            'user_id': user.id,
            'name': businessName,
            'email': email,
            'phone': phone,
            'state': state,
            'state_code': stateCode,
            'is_active': true,
            'is_deleted': false,
            'invoice_prefix': 'INV-',
            'next_invoice_number': 1001,
            'currency': 'INR',
          }, onConflict: 'user_id');
        } catch (e) {
          debugPrint('Business insert notice: $e');
        }

        if (res.session?.accessToken != null) {
          await _storage.saveTokens(
            accessToken: res.session!.accessToken,
            refreshToken: res.session!.refreshToken,
          );
          constant.userToken = res.session!.accessToken;
          constant.userId = user.id;
          constant.isLoggedIn = true;
        }
        await SharedPreferencesHelper.setActiveBusinessId(1);
        await getUserData.getActiveBusiness();
      }

      return RegisterResult(user: newUser, hasActiveSession: hasActiveSession);
    } catch (e) {
      debugPrint('Supabase registration error: $e');
      rethrow;
    }
  }
}
