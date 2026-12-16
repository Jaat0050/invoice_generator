import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppFunctions/app_colors.dart';
import '../../../../AppFunctions/app_dimensions.dart';
import '../../../../AppFunctions/app_navigation_methods.dart';
import '../../../../AppFunctions/app_theme.dart';
import '../../../../AppWidgets/app_button.dart';
import '../../../../AppWidgets/app_text_field.dart';
import '../../../../AppWidgets/image_upload_card.dart';
import '../../../BottomNav/bottom_nav.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../data/repo/onboarding_repository.dart';

class BusinessSetupWizardScreen extends StatelessWidget {
  final OnboardingRepository? repository;

  const BusinessSetupWizardScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingBloc(repository: repository ?? OnboardingRepository()),
      child: const _BusinessSetupWizardView(),
    );
  }
}

class _BusinessSetupWizardView extends StatefulWidget {
  const _BusinessSetupWizardView();

  @override
  State<_BusinessSetupWizardView> createState() => _BusinessSetupWizardViewState();
}

class _BusinessSetupWizardViewState extends State<_BusinessSetupWizardView> {
  final _businessNameCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  final _upiCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();

  final _prefixCtrl = TextEditingController(text: 'INV-');
  final _sequenceCtrl = TextEditingController(text: '1001');

  static const Map<String, String> _stateMap = {
    '27': 'Maharashtra',
    '07': 'Delhi',
    '29': 'Karnataka',
    '33': 'Tamil Nadu',
    '24': 'Gujarat',
    '36': 'Telangana',
    '09': 'Uttar Pradesh',
  };

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _gstinCtrl.dispose();
    _cityCtrl.dispose();
    _upiCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountNumberCtrl.dispose();
    _ifscCtrl.dispose();
    _prefixCtrl.dispose();
    _sequenceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingBloc, OnboardingState>(
      listenWhen: (prev, curr) =>
          prev.navigation != curr.navigation || prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.navigation == OnboardingNavigation.dashboard) {
          context.read<OnboardingBloc>().add(const ClearOnboardingNavigationEvent());
          appNavigationMethods.pushAndRemoveUntilNavigation(context, const BottomNavScreen());
          return;
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<OnboardingBloc>().add(const ClearOnboardingNavigationEvent());
        }
      },
      child: BlocBuilder<OnboardingBloc, OnboardingState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Setup Your Business'),
              leading: state.currentStep > 0
                  ? IconButton(
                      tooltip: 'Previous step',
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.read<OnboardingBloc>().add(const PreviousOnboardingStepEvent()),
                    )
                  : null,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    color: AppColors.surface,
                    child: Row(
                      children: [
                        _buildStepBubble(state.currentStep, 0, 'Profile'),
                        _buildStepLine(state.currentStep, 0),
                        _buildStepBubble(state.currentStep, 1, 'Payments'),
                        _buildStepLine(state.currentStep, 1),
                        _buildStepBubble(state.currentStep, 2, 'Invoicing'),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: AppDimensions.pagePadding,
                      child: _buildCurrentStepContent(context, state),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      children: [
                        if (state.currentStep > 0)
                          Expanded(
                            child: AppButton(
                              label: 'Back',
                              variant: ButtonVariant.outline,
                              onPressed: () =>
                                  context.read<OnboardingBloc>().add(const PreviousOnboardingStepEvent()),
                            ),
                          ),
                        if (state.currentStep > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: AppButton(
                            label: state.currentStep == 2 ? 'Finish & Launch' : 'Continue',
                            icon: state.currentStep == 2 ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
                            isLoading: state.isButtonLoading,
                            onPressed: () {
                              if (state.currentStep < 2) {
                                context.read<OnboardingBloc>().add(const NextOnboardingStepEvent());
                              } else {
                                context.read<OnboardingBloc>().add(
                                      CompleteOnboardingEvent(
                                        businessName: _businessNameCtrl.text,
                                        gstin: _gstinCtrl.text,
                                        city: _cityCtrl.text,
                                        upiId: _upiCtrl.text,
                                        bankName: _bankNameCtrl.text,
                                        accountNumber: _accountNumberCtrl.text,
                                        ifsc: _ifscCtrl.text,
                                        prefix: _prefixCtrl.text,
                                        sequence: _sequenceCtrl.text,
                                      ),
                                    );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepBubble(int currentStep, int stepIndex, String title) {
    final isActive = currentStep == stepIndex;
    final isDone = currentStep > stepIndex;

    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: isDone ? AppColors.success : (isActive ? AppColors.primary : AppColors.border),
          child: isDone
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : Text(
                  '${stepIndex + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : AppColors.textMuted,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int currentStep, int afterStep) {
    final isPassed = currentStep > afterStep;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: isPassed ? AppColors.success : AppColors.border,
      ),
    );
  }

  Widget _buildCurrentStepContent(BuildContext context, OnboardingState state) {
    switch (state.currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Step 1: Business Identity', style: AppTypography.headingMedium),
            const SizedBox(height: 4),
            Text('Set up your company details for tax invoices.', style: AppTypography.bodySmall),
            const SizedBox(height: 20),
            AppTextField(label: 'Business / Trade Name *', hint: 'e.g. Acme Enterprises', controller: _businessNameCtrl),
            const SizedBox(height: 14),
            AppTextField(label: 'GSTIN (Optional)', hint: '27AABCA1234F1Z5', controller: _gstinCtrl),
            const SizedBox(height: 14),
            AppTextField(label: 'City', hint: 'Mumbai', controller: _cityCtrl),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: state.stateCode,
              decoration: const InputDecoration(labelText: 'Primary State of Operations'),
              items: _stateMap.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text('${e.key} - ${e.value}')))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  context.read<OnboardingBloc>().add(
                        UpdateOnboardingStateCodeEvent(stateCode: v, stateName: _stateMap[v] ?? 'Maharashtra'),
                      );
                }
              },
            ),
            const SizedBox(height: 18),
            ImageUploadCard(
              title: 'Company Logo',
              subtitle: 'Optional branding for invoice header.',
              currentUrl: state.logoUrl,
              onImageUpdated: (url) => context.read<OnboardingBloc>().add(UpdateOnboardingLogoEvent(url)),
            ),
            const SizedBox(height: 12),
            ImageUploadCard(
              title: 'Authorized Signature *',
              subtitle: 'Mandatory signature for all tax invoices.',
              isSignature: true,
              currentUrl: state.signatureUrl,
              onImageUpdated: (url) => context.read<OnboardingBloc>().add(UpdateOnboardingSignatureEvent(url)),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Step 2: Payment Details', style: AppTypography.headingMedium),
            const SizedBox(height: 4),
            Text('Enter accounts where clients will pay invoices.', style: AppTypography.bodySmall),
            const SizedBox(height: 20),
            AppTextField(
              label: 'UPI ID for QR Code',
              hint: 'company@icici',
              controller: _upiCtrl,
              prefixIcon: const Icon(Icons.qr_code_2_rounded),
            ),
            const SizedBox(height: 14),
            AppTextField(label: 'Bank Name', hint: 'HDFC Bank', controller: _bankNameCtrl),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Account Number',
              hint: '50200012345678',
              controller: _accountNumberCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),
            AppTextField(label: 'IFSC Code', hint: 'HDFC0001234', controller: _ifscCtrl),
          ],
        );
      case 2:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Step 3: Invoice Numbering', style: AppTypography.headingMedium),
            const SizedBox(height: 4),
            Text('Configure standard prefixes and starting numbers.', style: AppTypography.bodySmall),
            const SizedBox(height: 20),
            AppTextField(label: 'Invoice Prefix', hint: 'INV-', controller: _prefixCtrl, onChanged: (_) => setState(() {})),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Starting Invoice Number',
              hint: '1001',
              controller: _sequenceCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: AppDimensions.roundedMd),
              child: Row(
                children: [
                  const Icon(Icons.celebration_rounded, color: AppColors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Preview: Your first invoice will be ${_prefixCtrl.text}${_sequenceCtrl.text}',
                      style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}
