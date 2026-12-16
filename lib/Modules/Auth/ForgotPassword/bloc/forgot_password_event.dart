import 'package:equatable/equatable.dart';

abstract class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();

  @override
  List<Object?> get props => [];
}

class SendResetOtpEvent extends ForgotPasswordEvent {
  final String email;

  const SendResetOtpEvent(this.email);

  @override
  List<Object?> get props => [email];
}

class SubmitNewPasswordEvent extends ForgotPasswordEvent {
  final String email;
  final String otp;
  final String newPassword;

  const SubmitNewPasswordEvent({
    required this.email,
    required this.otp,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, otp, newPassword];
}

class ClearForgotPasswordEvent extends ForgotPasswordEvent {
  const ClearForgotPasswordEvent();
}
