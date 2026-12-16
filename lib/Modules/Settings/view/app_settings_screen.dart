import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../data/model/app_settings_model.dart';
import '../data/repo/settings_repository.dart';

class AppSettingsScreen extends StatelessWidget {
  final SettingsRepository? repository;

  const AppSettingsScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsBloc(repository: repository ?? SettingsRepository())
        ..add(const InitializeSettingsEvent()),
      child: const _AppSettingsView(),
    );
  }
}

class _AppSettingsView extends StatefulWidget {
  const _AppSettingsView();

  @override
  State<_AppSettingsView> createState() => _AppSettingsViewState();
}

class _AppSettingsViewState extends State<_AppSettingsView> {
  final _notesCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();
  bool _initialized = false;
  late AppSettingsState _localSettings = const AppSettingsState();

  @override
  void dispose() {
    _notesCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  void _populate(AppSettingsState settings) {
    if (_initialized) return;
    _initialized = true;
    _localSettings = settings;
    _notesCtrl.text = settings.defaultNotes;
    _termsCtrl.text = settings.defaultTerms;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (prev, curr) => curr.status != prev.status || curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.status == SettingsStatus.ready && !_initialized) {
          setState(() => _populate(state.appSettings));
        }
        if (state.status == SettingsStatus.saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage ?? 'Settings saved!')),
          );
          context.read<SettingsBloc>().add(const ClearSettingsFeedbackEvent());
        } else if (state.status == SettingsStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<SettingsBloc>().add(const ClearSettingsFeedbackEvent());
        }
      },
      builder: (context, state) {
        if (state.status == SettingsStatus.ready && !_initialized) {
          _populate(state.appSettings);
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(context: context, title: 'App Settings'),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: ListView(
              padding: AppDimensions.pagePadding,
              children: [
                Text('Invoice Defaults', style: AppTypography.headingSmall),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Default Payment Due Terms', style: AppTypography.labelLarge),
                      const SizedBox(height: 8),
                      DropdownButton<int>(
                        isExpanded: true,
                        value: _localSettings.defaultDueDays,
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Due on Receipt (0 Days)')),
                          DropdownMenuItem(value: 7, child: Text('Net 7 Days')),
                          DropdownMenuItem(value: 15, child: Text('Net 15 Days')),
                          DropdownMenuItem(value: 30, child: Text('Net 30 Days')),
                          DropdownMenuItem(value: 45, child: Text('Net 45 Days')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _localSettings = _localSettings.copyWith(defaultDueDays: v));
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Auto Round-Off Grand Total'),
                        subtitle: const Text('Rounds paise to nearest rupee cleanly'),
                        value: _localSettings.autoRoundOff,
                        onChanged: (v) {
                          setState(() => _localSettings = _localSettings.copyWith(autoRoundOff: v));
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Indian Numbering Format (₹1,00,000)'),
                        subtitle: const Text('Standard Indian Lakhs/Crores formatting'),
                        value: _localSettings.useIndianNumbering,
                        onChanged: (v) {
                          setState(() => _localSettings = _localSettings.copyWith(useIndianNumbering: v));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Default Customer Notes',
                  controller: _notesCtrl,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Default Terms & Conditions',
                  controller: _termsCtrl,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Save Preferences',
                  isLoading: state.isButtonLoading,
                  onPressed: () {
                    final next = _localSettings.copyWith(
                      defaultNotes: _notesCtrl.text.trim(),
                      defaultTerms: _termsCtrl.text.trim(),
                    );
                    context.read<SettingsBloc>().add(SaveAppSettingsEvent(next));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
