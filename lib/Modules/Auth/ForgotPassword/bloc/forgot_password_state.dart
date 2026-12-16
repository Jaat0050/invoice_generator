import 'package:equatable/equatable.dart';

enum ForgotPasswordStatus { initial, loading, buttonLoading, success, failure }

enum ForgotPasswordNavigation { none, backToLogin }

class ForgotPasswordState extends Equatable {
  final ForgotPasswordStatus status;
  final ForgotPasswordNavigation navigation;
  final bool otpSent;
  final String? infoMessage;
  final String? errorMessage;

  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.navigation = ForgotPasswordNavigation.none,
    this.otpSent = false,
    this.infoMessage,
    this.errorMessage,
  });

  bool get isButtonLoading => status == ForgotPasswordStatus.buttonLoading;

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    ForgotPasswordNavigation? navigation,
    bool? otpSent,
    String? infoMessage,
    String? errorMessage,
    bool clearNavigation = false,
    bool clearMessages = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      navigation: clearNavigation ? ForgotPasswordNavigation.none : (navigation ?? this.navigation),
      otpSent: otpSent ?? this.otpSent,
      infoMessage: clearMessages ? null : (infoMessage ?? this.infoMessage),
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, navigation, otpSent, infoMessage, errorMessage];
}
