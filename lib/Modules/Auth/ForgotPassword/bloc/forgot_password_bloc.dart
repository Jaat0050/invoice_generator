import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../AppFunctions/utils/validators.dart';
import '../data/repo/forgot_password_repository.dart';
import 'forgot_password_event.dart';
import 'forgot_password_state.dart';

class ForgotPasswordBloc extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final ForgotPasswordRepository repository;

  ForgotPasswordBloc({required this.repository}) : super(const ForgotPasswordState()) {
    on<SendResetOtpEvent>(_onSendOtp);
    on<SubmitNewPasswordEvent>(_onResetPassword);
    on<ClearForgotPasswordEvent>(_onClear);
  }

  Future<void> _onSendOtp(SendResetOtpEvent event, Emitter<ForgotPasswordState> emit) async {
    final email = event.email.trim();
    if (email.isEmpty || Validators.email(email) != null) {
      emit(state.copyWith(errorMessage: 'Please enter a valid email address'));
      return;
    }

    emit(state.copyWith(status: ForgotPasswordStatus.buttonLoading, clearMessages: true));
    try {
      await repository.sendPasswordResetOtp(email);
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.success,
          otpSent: true,
          infoMessage: '6-digit verification code sent to your email!',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: ForgotPasswordStatus.failure, errorMessage: 'Failed to send code: $e'));
    }
  }

  Future<void> _onResetPassword(SubmitNewPasswordEvent event, Emitter<ForgotPasswordState> emit) async {
    if (event.otp.trim().length < 4 || event.newPassword.length < 6) {
      emit(state.copyWith(errorMessage: 'Please provide valid OTP and at least 6-char password'));
      return;
    }

    emit(state.copyWith(status: ForgotPasswordStatus.buttonLoading, clearMessages: true));
    try {
      await repository.resetPassword(
        email: event.email.trim(),
        otp: event.otp.trim(),
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.success,
          navigation: ForgotPasswordNavigation.backToLogin,
          infoMessage: 'Password reset successfully! Please sign in.',
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: ForgotPasswordStatus.failure, errorMessage: 'Failed to reset password: $e'));
    }
  }

  void _onClear(ClearForgotPasswordEvent event, Emitter<ForgotPasswordState> emit) {
    emit(state.copyWith(clearMessages: true, clearNavigation: true));
  }
}
