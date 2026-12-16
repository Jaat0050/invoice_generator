import '../../../../../AppData/userData/model/user_data_model.dart';

class LoginResult {
  final bool success;
  final UserDataModel? user;
  final String? message;

  const LoginResult({
    required this.success,
    this.user,
    this.message,
  });
}
