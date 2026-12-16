import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, buttonLoading, success, failure }

enum LoginNavigation { none, dashboard }

class LoginState extends Equatable {
  final LoginStatus status;
  final LoginNavigation navigation;
  final bool obscurePassword;
  final String? errorMessage;

  const LoginState({
    this.status = LoginStatus.initial,
    this.navigation = LoginNavigation.none,
    this.obscurePassword = true,
    this.errorMessage,
  });

  bool get isLoading => status == LoginStatus.loading;
  bool get isButtonLoading => status == LoginStatus.buttonLoading;

  LoginState copyWith({
    LoginStatus? status,
    LoginNavigation? navigation,
    bool? obscurePassword,
    String? errorMessage,
    bool clearNavigation = false,
    bool clearErrorMessage = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      navigation: clearNavigation ? LoginNavigation.none : (navigation ?? this.navigation),
      obscurePassword: obscurePassword ?? this.obscurePassword,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, navigation, obscurePassword, errorMessage];
}
