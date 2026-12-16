import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppFunctions/app_assets.dart';
import '../../../../AppFunctions/app_colors.dart';
import '../../../../AppFunctions/app_dimensions.dart';
import '../../../../AppFunctions/app_navigation_methods.dart';
import '../../../../AppFunctions/app_strings.dart';
import '../../../../AppFunctions/app_theme.dart';
import '../../../../AppFunctions/utils/validators.dart';
import '../../../../AppWidgets/app_button.dart';
import '../../../../AppWidgets/app_text_field.dart';
import '../../../../AppWidgets/responsive_wrapper.dart';
import '../../../BottomNav/bottom_nav.dart';
import '../../ForgotPassword/view/forgot_password_screen.dart';
import '../../Register/view/register_screen.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';
import '../data/repo/login_repository.dart';

class LoginScreen extends StatelessWidget {
  final LoginRepository? repository;

  const LoginScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(repository: repository ?? LoginRepository()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(
          SubmitLoginEvent(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (prev, curr) =>
          (prev.navigation != curr.navigation && curr.navigation != LoginNavigation.none) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.navigation == LoginNavigation.dashboard) {
          context.read<LoginBloc>().add(const ClearLoginNavigationEvent());
          appNavigationMethods.pushAndRemoveUntilNavigation(context, const BottomNavScreen());
          return;
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<LoginBloc>().add(const ClearLoginNavigationEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: ResponsiveWrapper(
                maxWidth: 480,
                child: BlocBuilder<LoginBloc, LoginState>(
                  builder: (context, state) {
                    return Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                borderRadius: AppDimensions.roundedXl,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x334F46E5),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: AppDimensions.roundedXl,
                                child: Image.asset(
                                  AppAsset.appIcon,
                                  semanticLabel: 'Invoicify logo',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                                    child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 36),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppStrings.appName,
                            style: AppTypography.displayLarge.copyWith(fontSize: 28),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.loginSubtitle,
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 36),
                          AppTextField(
                            label: 'Email Address',
                            hint: 'name@business.com',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: const Icon(Icons.email_outlined),
                            validator: (v) => Validators.required(v) ?? Validators.email(v),
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Password',
                            hint: '••••••••',
                            controller: _passwordController,
                            obscureText: state.obscurePassword,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: state.obscurePassword ? 'Show password' : 'Hide password',
                              icon: Icon(
                                state.obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              ),
                              onPressed: () =>
                                  context.read<LoginBloc>().add(const ToggleLoginPasswordVisibilityEvent()),
                            ),
                            validator: (v) => Validators.required(v, 'Please enter your password'),
                          ),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () =>
                                  appNavigationMethods.pushNavigation(context, const ForgotPasswordScreen()),
                              child: Text(
                                'Forgot Password?',
                                style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Sign In',
                            isLoading: state.isButtonLoading,
                            onPressed: _handleLogin,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account? ", style: AppTypography.bodySmall),
                              GestureDetector(
                                onTap: () => appNavigationMethods.pushNavigation(context, const RegisterScreen()),
                                child: Text(
                                  'Create One',
                                  style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
