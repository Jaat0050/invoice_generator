import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppFunctions/app_colors.dart';
import '../../../../AppFunctions/app_dimensions.dart';
import '../../../../AppFunctions/app_navigation_methods.dart';
import '../../../../AppFunctions/app_theme.dart';
import '../../../../AppWidgets/app_button.dart';
import '../../../../AppWidgets/app_text_field.dart';
import '../../../../AppWidgets/common_app_bar_widget.dart';
import '../bloc/forgot_password_bloc.dart';
import '../bloc/forgot_password_event.dart';
import '../bloc/forgot_password_state.dart';
import '../data/repo/forgot_password_repository.dart';

class ForgotPasswordScreen extends StatelessWidget {
  final ForgotPasswordRepository? repository;

  const ForgotPasswordScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ForgotPasswordBloc(repository: repository ?? ForgotPasswordRepository()),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          prev.infoMessage != curr.infoMessage ||
          prev.errorMessage != curr.errorMessage ||
          prev.navigation != curr.navigation,
      listener: (context, state) {
        if (state.infoMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.infoMessage!)));
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
        }
        if (state.navigation == ForgotPasswordNavigation.backToLogin) {
          context.read<ForgotPasswordBloc>().add(const ClearForgotPasswordEvent());
          appNavigationMethods.goBack(context);
          return;
        }
        if (state.infoMessage != null || state.errorMessage != null) {
          context.read<ForgotPasswordBloc>().add(const ClearForgotPasswordEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBarBuilder(context: context, title: 'Reset Password'),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppDimensions.pagePadding,
            child: BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_reset_rounded, size: 36, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      state.otpSent ? 'Enter Verification Code' : 'Forgot Password?',
                      style: AppTypography.headingLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.otpSent
                          ? 'We sent a 6-digit recovery code to ${_emailController.text.trim()}'
                          : 'Enter your registered email address and we will send you an OTP to reset your password.',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    if (!state.otpSent) ...[
                      AppTextField(
                        label: 'Registered Email',
                        hint: 'name@company.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Send Recovery Code',
                        icon: Icons.send_rounded,
                        isLoading: state.isButtonLoading,
                        onPressed: () =>
                            context.read<ForgotPasswordBloc>().add(SendResetOtpEvent(_emailController.text)),
                      ),
                    ] else ...[
                      AppTextField(
                        label: '6-Digit Code',
                        hint: '123456',
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.pin_outlined, size: 20),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'New Password',
                        hint: '••••••••',
                        controller: _newPasswordController,
                        obscureText: true,
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Update Password & Login',
                        icon: Icons.check_circle_outline_rounded,
                        isLoading: state.isButtonLoading,
                        onPressed: () => context.read<ForgotPasswordBloc>().add(
                              SubmitNewPasswordEvent(
                                email: _emailController.text,
                                otp: _otpController.text,
                                newPassword: _newPasswordController.text,
                              ),
                            ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
