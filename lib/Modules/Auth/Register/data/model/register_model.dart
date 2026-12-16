import '../../../../../AppData/userData/model/user_data_model.dart';

class RegisterResult {
  final UserDataModel user;
  final bool hasActiveSession;

  const RegisterResult({
    required this.user,
    required this.hasActiveSession,
  });
}
