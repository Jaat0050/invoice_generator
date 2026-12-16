import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppFunctions/app_colors.dart';
import '../../../../AppFunctions/app_dimensions.dart';
import '../../../../AppFunctions/app_navigation_methods.dart';
import '../../../../AppFunctions/app_theme.dart';
import '../../../../AppFunctions/utils/validators.dart';
import '../../../../AppWidgets/app_button.dart';
import '../../../../AppWidgets/app_text_field.dart';
import '../../../../AppWidgets/common_app_bar_widget.dart';
import '../../../../AppWidgets/responsive_wrapper.dart';
import '../../../BottomNav/bottom_nav.dart';
import '../bloc/register_bloc.dart';
import '../bloc/register_event.dart';
import '../bloc/register_state.dart';
import '../data/repo/register_repository.dart';

class RegisterScreen extends StatelessWidget {
  final RegisterRepository? repository;

  const RegisterScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(repository: repository ?? RegisterRepository()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _businessNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterBloc>().add(
          SubmitRegisterEvent(
            name: _nameController.text.trim(),
            businessName: _businessNameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterBloc, RegisterState>(
      listenWhen: (prev, curr) =>
          (prev.navigation != curr.navigation && curr.navigation != RegisterNavigation.none) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.navigation == RegisterNavigation.dashboard) {
          context.read<RegisterBloc>().add(const ClearRegisterNavigationEvent());
          appNavigationMethods.pushAndRemoveUntilNavigation(context, const BottomNavScreen());
          return;
        }
        if (state.navigation == RegisterNavigation.verifyEmail) {
          context.read<RegisterBloc>().add(const ClearRegisterNavigationEvent());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully! Please check your email to confirm if needed, then sign in.'),
              duration: Duration(seconds: 4),
            ),
          );
          appNavigationMethods.goBack(context);
          return;
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<RegisterBloc>().add(const ClearRegisterNavigationEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBarBuilder(context: context, title: 'Create Account'),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: AppDimensions.pagePadding,
            child: ResponsiveWrapper(
              maxWidth: 520,
              child: BlocBuilder<RegisterBloc, RegisterState>(
                builder: (context, state) {
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 10),
                        Text('Get Started with Invoicify', style: AppTypography.headingLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Create GST-compliant invoices in under 60 seconds.',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          label: 'Full Name *',
                          hint: 'e.g. Mukund Sharma',
                          controller: _nameController,
                          prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                          validator: (v) => Validators.required(v, 'Name'),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Business / Company Name *',
                          hint: 'e.g. Acme Enterprises Pvt Ltd',
                          controller: _businessNameController,
                          prefixIcon: const Icon(Icons.business_rounded, size: 20),
                          validator: (v) => Validators.required(v, 'Business Name'),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Work Email *',
                          hint: 'name@business.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: const Icon(Icons.email_outlined, size: 20),
                          validator: (v) => Validators.required(v) ?? Validators.email(v),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Phone Number (Optional)',
                          hint: '9876543210',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                          validator: Validators.phone,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: state.selectedState,
                          decoration: const InputDecoration(
                            labelText: 'Business State (for GST) *',
                            prefixIcon: Icon(Icons.map_outlined, size: 20),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Maharashtra', child: Text('Maharashtra (27)')),
                            DropdownMenuItem(value: 'Delhi', child: Text('Delhi (07)')),
                            DropdownMenuItem(value: 'Karnataka', child: Text('Karnataka (29)')),
                            DropdownMenuItem(value: 'Tamil Nadu', child: Text('Tamil Nadu (33)')),
                            DropdownMenuItem(value: 'Gujarat', child: Text('Gujarat (24)')),
                            DropdownMenuItem(value: 'Uttar Pradesh', child: Text('Uttar Pradesh (09)')),
                            DropdownMenuItem(value: 'Telangana', child: Text('Telangana (36)')),
                            DropdownMenuItem(value: 'West Bengal', child: Text('West Bengal (19)')),
                            DropdownMenuItem(value: 'Rajasthan', child: Text('Rajasthan (08)')),
                            DropdownMenuItem(value: 'Haryana', child: Text('Haryana (06)')),
                            DropdownMenuItem(value: 'Kerala', child: Text('Kerala (32)')),
                            DropdownMenuItem(value: 'Madhya Pradesh', child: Text('Madhya Pradesh (23)')),
                            DropdownMenuItem(value: 'Punjab', child: Text('Punjab (03)')),
                            DropdownMenuItem(value: 'Bihar', child: Text('Bihar (10)')),
                            DropdownMenuItem(value: 'Andhra Pradesh', child: Text('Andhra Pradesh (37)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              context.read<RegisterBloc>().add(SelectRegisterStateEvent(val));
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Password *',
                          hint: '••••••••',
                          controller: _passwordController,
                          obscureText: true,
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                          validator: (v) {
                            if (v == null || v.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          label: 'Create Free Account',
                          icon: Icons.arrow_forward_rounded,
                          isLoading: state.isButtonLoading,
                          onPressed: _handleRegister,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Already have an account? ', style: AppTypography.bodySmall),
                            GestureDetector(
                              onTap: () => appNavigationMethods.goBack(context),
                              child: Text(
                                'Sign In',
                                style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
