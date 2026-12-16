import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/local/constants.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppWidgets/dialogs/logout_function_dialog.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/robust_cached_image.dart';
import '../../Items/view/item_list_screen.dart';
import '../../Payments/view/payment_history_screen.dart';
import '../../Reports/view/reports_screen.dart';
import '../../Templates/view/template_selector_screen.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../data/repo/settings_repository.dart';
import 'app_settings_screen.dart';
import 'bank_upi_settings_screen.dart';
import 'business_profile_screen.dart';

class MoreMenuScreen extends StatefulWidget {
  final SettingsRepository? repository;
  final ValueNotifier<int>? refreshTrigger;

  const MoreMenuScreen({super.key, this.repository, this.refreshTrigger});

  @override
  State<MoreMenuScreen> createState() => _MoreMenuScreenState();
}

class _MoreMenuScreenState extends State<MoreMenuScreen> {
  late final SettingsBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = SettingsBloc(repository: widget.repository ?? SettingsRepository())
      ..add(const InitializeSettingsEvent());
    widget.refreshTrigger?.addListener(_onExternalRefresh);
  }

  void _onExternalRefresh() {
    _bloc.add(const RefreshSettingsEvent());
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_onExternalRefresh);
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: _MoreMenuView(repository: widget.repository),
    );
  }
}

class _MoreMenuView extends StatelessWidget {
  final SettingsRepository? repository;

  const _MoreMenuView({this.repository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('More & Settings', style: AppTypography.headingMedium),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final business = state.business ??
              BusinessModel(
                id: constant.activeBusinessId,
                name: constant.businessName,
                state: constant.businessState,
                stateCode: constant.businessStateCode,
              );

          return ResponsiveWrapper(
            maxWidth: 1000,
            child: ListView(
              padding: AppDimensions.pagePadding,
              children: [
                Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedLg,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      if (business.logoUrl != null && business.logoUrl!.isNotEmpty)
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: AppDimensions.roundedMd,
                            border: Border.all(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: RobustCachedImage(
                            imageUrl: business.logoUrl,
                            width: 56,
                            height: 56,
                            fit: BoxFit.contain,
                            semanticLabel: '${business.name} logo',
                          ),
                        )
                      else
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            business.name.isNotEmpty ? business.name[0].toUpperCase() : 'B',
                            style: AppTypography.displayMedium.copyWith(color: AppColors.primary, fontSize: 22),
                          ),
                        ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(business.name, style: AppTypography.headingSmall),
                            const SizedBox(height: 2),
                            Text(
                              business.gstin != null && business.gstin!.isNotEmpty
                                  ? 'GSTIN: ${business.gstin}'
                                  : 'Add your GSTIN & business address',
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit Business Profile',
                        icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                        onPressed: () async {
                          final bloc = context.read<SettingsBloc>();
                          await appNavigationMethods.pushNavigation(
                            context,
                            BusinessProfileScreen(repository: repository),
                          );
                          if (context.mounted) {
                            bloc.add(const RefreshSettingsEvent());
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeader('Business & Configuration'),
                _MenuCard([
                  _MenuItem(
                    icon: Icons.business_outlined,
                    title: 'Business Profile & Logo',
                    subtitle: 'Name, GSTIN, Address, Signature',
                    onTap: () async {
                      final bloc = context.read<SettingsBloc>();
                      await appNavigationMethods.pushNavigation(
                        context,
                        BusinessProfileScreen(repository: repository),
                      );
                      if (context.mounted) {
                        bloc.add(const RefreshSettingsEvent());
                      }
                    },
                  ),
                  _MenuItem(
                    icon: Icons.account_balance_outlined,
                    title: 'Bank & UPI Payment Settings',
                    subtitle: 'Show QR codes and bank transfer details',
                    onTap: () => appNavigationMethods.pushNavigation(
                      context,
                      BankUpiSettingsScreen(repository: repository),
                    ),
                  ),
                  _MenuItem(
                    icon: Icons.palette_outlined,
                    title: 'Invoice Templates',
                    subtitle: 'Classic, Minimal, Corporate & Colors',
                    onTap: () => appNavigationMethods.pushNavigation(
                      context,
                      const TemplateSelectorScreen(),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                _SectionHeader('Inventory & Finance'),
                _MenuCard([
                  _MenuItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Items & Services Catalog',
                    subtitle: 'Manage rates, HSN codes & default taxes',
                    onTap: () => appNavigationMethods.pushNavigation(context, const ItemListScreen()),
                  ),
                  _MenuItem(
                    icon: Icons.payments_outlined,
                    title: 'Payment Ledger History',
                    subtitle: 'Track receipts across UPI, Bank, Cash',
                    onTap: () => appNavigationMethods.pushNavigation(context, const PaymentHistoryScreen()),
                  ),
                  _MenuItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Financial & GST Reports',
                    subtitle: 'Monthly revenue, GSTR-1 CSV & customer ledger',
                    onTap: () => appNavigationMethods.pushNavigation(context, const ReportsScreen()),
                  ),
                ]),
                const SizedBox(height: 20),
                _SectionHeader('Preferences'),
                _MenuCard([
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    title: 'App Settings',
                    subtitle: 'Numbering, round-off & default terms',
                    onTap: () => appNavigationMethods.pushNavigation(
                      context,
                      AppSettingsScreen(repository: repository),
                    ),
                  ),
                ]),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.errorLight,
                    foregroundColor: AppColors.errorDark,
                    elevation: 0,
                  ),
                  onPressed: () => showLogoutDialog(context),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textSecondary,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<Widget> children;

  const _MenuCard(this.children);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          return Column(
            children: [
              entry.value,
              if (entry.key < children.length - 1) const Divider(height: 1, indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: AppDimensions.roundedSm,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: AppTypography.labelLarge),
      subtitle: Text(subtitle, style: AppTypography.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
