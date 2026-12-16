import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../AppData/remote/supabase_config.dart';

class ForgotPasswordRepository {
  Future<void> sendPasswordResetOtp(String email) async {
    final sb = SupabaseConfig.client;
    if (sb == null) throw Exception('Supabase client is not configured');
    await sb.auth.resetPasswordForEmail(email);
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final sb = SupabaseConfig.client;
    if (sb == null) throw Exception('Supabase client is not configured');
    await sb.auth.verifyOTP(type: OtpType.recovery, email: email, token: otp);
    await sb.auth.updateUser(UserAttributes(password: newPassword));
  }
}
