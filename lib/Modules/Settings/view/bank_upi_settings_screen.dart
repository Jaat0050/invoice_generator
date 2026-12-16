import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../data/repo/settings_repository.dart';

class BankUpiSettingsScreen extends StatelessWidget {
  final SettingsRepository? repository;

  const BankUpiSettingsScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsBloc(repository: repository ?? SettingsRepository())
        ..add(const InitializeSettingsEvent()),
      child: const _BankUpiSettingsView(),
    );
  }
}

class _BankUpiSettingsView extends StatefulWidget {
  const _BankUpiSettingsView();

  @override
  State<_BankUpiSettingsView> createState() => _BankUpiSettingsViewState();
}

class _BankUpiSettingsViewState extends State<_BankUpiSettingsView> {
  final _bankNameCtrl = TextEditingController();
  final _accountNoCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();
  final _upiIdCtrl = TextEditingController();
  bool _initialized = false;
  BusinessModel? _baseBusiness;

  @override
  void dispose() {
    _bankNameCtrl.dispose();
    _accountNoCtrl.dispose();
    _ifscCtrl.dispose();
    _branchCtrl.dispose();
    _upiIdCtrl.dispose();
    super.dispose();
  }

  void _populate(BusinessModel biz) {
    if (_initialized) return;
    _initialized = true;
    _baseBusiness = biz;
    _bankNameCtrl.text = biz.bankName ?? '';
    _accountNoCtrl.text = biz.bankAccountNumber ?? '';
    _ifscCtrl.text = biz.bankIfsc ?? '';
    _branchCtrl.text = biz.bankBranch ?? '';
    _upiIdCtrl.text = biz.upiId ?? '';
  }

  void _onSave() {
    final current = _baseBusiness ?? const BusinessModel(id: 1, name: 'My Business');
    final updated = current.copyWith(
      bankName: _bankNameCtrl.text.trim().isEmpty ? null : _bankNameCtrl.text.trim(),
      bankAccountNumber: _accountNoCtrl.text.trim().isEmpty ? null : _accountNoCtrl.text.trim(),
      bankIfsc: _ifscCtrl.text.trim().isEmpty ? null : _ifscCtrl.text.trim().toUpperCase(),
      bankBranch: _branchCtrl.text.trim().isEmpty ? null : _branchCtrl.text.trim(),
      upiId: _upiIdCtrl.text.trim().isEmpty ? null : _upiIdCtrl.text.trim(),
    );

    context.read<SettingsBloc>().add(
          SaveBusinessProfileEvent(updated, successMessage: 'Bank & UPI settings saved!'),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (prev, curr) => curr.status != prev.status || curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.business != null && !_initialized) {
          setState(() => _populate(state.business!));
        }
        if (state.status == SettingsStatus.saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage ?? 'Bank & UPI settings saved!')),
          );
          appNavigationMethods.goBack(context);
        } else if (state.status == SettingsStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<SettingsBloc>().add(const ClearSettingsFeedbackEvent());
        }
      },
      builder: (context, state) {
        if (state.business != null && !_initialized) {
          _populate(state.business!);
        }

        if (state.isLoading && state.business == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Bank & UPI Settings'),
            body: const ListShimmerBuilderWidget(itemCount: 3),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(context: context, title: 'Bank & UPI Settings'),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: ListView(
              padding: AppDimensions.pagePadding,
              children: [
                Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppDimensions.roundedMd,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code_2_rounded, color: AppColors.primary, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Adding your UPI ID automatically embeds a scannable dynamic UPI Payment QR Code directly onto every PDF invoice you send!',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.primaryDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'UPI ID (VPA) for Dynamic QR Codes',
                  hint: 'e.g. yourbusiness@okicici',
                  controller: _upiIdCtrl,
                  prefixIcon: const Icon(Icons.qr_code_scanner, size: 20),
                ),
                const SizedBox(height: 24),
                Text('Bank Account Transfer Details', style: AppTypography.headingSmall),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Bank Name',
                  hint: 'e.g. HDFC Bank',
                  controller: _bankNameCtrl,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Account Number',
                  hint: 'e.g. 50200012345678',
                  controller: _accountNoCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'IFSC Code',
                        hint: 'HDFC0000123',
                        controller: _ifscCtrl,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Branch Name',
                        hint: 'Andheri East',
                        controller: _branchCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Save Payment Details',
                  isLoading: state.isButtonLoading,
                  onPressed: _onSave,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
