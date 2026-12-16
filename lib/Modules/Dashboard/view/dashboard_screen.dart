import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/local/constants.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/kpi_card.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/custom_shimmer_widget.dart';
import '../../../AppWidgets/status_badge.dart';
import '../../Customers/view/customer_form_screen.dart';
import '../../Invoices/data/model/invoice_model.dart';
import '../../Invoices/view/create_invoice_wizard_screen.dart';
import '../../Invoices/view/invoice_detail_screen.dart';
import '../../Invoices/view/invoice_list_screen.dart';
import '../../Items/view/item_list_screen.dart';
import '../../Reports/view/reports_screen.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../data/model/dashboard_stats.dart';
import '../data/repo/dashboard_repository.dart';

class DashboardScreen extends StatefulWidget {
  final DashboardRepository? repository;
  final VoidCallback? onViewAllInvoices;
  final ValueNotifier<int>? refreshTrigger;

  const DashboardScreen({
    super.key,
    this.repository,
    this.onViewAllInvoices,
    this.refreshTrigger,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = DashboardBloc(repository: widget.repository ?? DashboardRepository())
      ..add(const InitializeDashboardEvent());
    widget.refreshTrigger?.addListener(_onExternalRefresh);
  }

  void _onExternalRefresh() {
    _bloc.add(const RefreshDashboardEvent());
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
      child: _DashboardView(onViewAllInvoices: widget.onViewAllInvoices),
    );
  }
}

class _DashboardView extends StatelessWidget {
  final VoidCallback? onViewAllInvoices;

  const _DashboardView({this.onViewAllInvoices});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          final businessName = state.business?.name ?? constant.businessName;

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<DashboardBloc>().add(const RefreshDashboardEvent());
              },
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    floating: true,
                    backgroundColor: AppColors.surface,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          businessName,
                          style: AppTypography.headingMedium.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Financial Overview',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    actions: [
                      IconButton(
                        tooltip: 'Reports & Analytics',
                        icon: const Icon(Icons.bar_chart_rounded, color: AppColors.textPrimary),
                        onPressed: () {
                          appNavigationMethods.pushNavigation(context, const ReportsScreen());
                        },
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: ResponsiveWrapper(
                      maxWidth: 1000,
                      padding: AppDimensions.pagePadding,
                      child: _buildBody(context, state),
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

  Widget _buildBody(BuildContext context, DashboardState state) {
    if (state.isLoading && state.business == null) {
      return const Column(
        children: [
          CustomShimmerWidget(height: 120, borderRadius: BorderRadius.all(Radius.circular(16))),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: CustomShimmerWidget(height: 110, borderRadius: BorderRadius.all(Radius.circular(16)))),
              SizedBox(width: 12),
              Expanded(child: CustomShimmerWidget(height: 110, borderRadius: BorderRadius.all(Radius.circular(16)))),
            ],
          ),
          SizedBox(height: 24),
          CustomShimmerWidget(height: 180, borderRadius: BorderRadius.all(Radius.circular(16))),
        ],
      );
    }

    if (state.status == DashboardStatus.failure && state.business == null) {
      return EmptyStateView(
        title: 'Unable to Load Dashboard',
        description: state.errorMessage ?? 'Please check your connection and try again.',
        icon: Icons.cloud_off_rounded,
        actionLabel: 'Retry',
        onAction: () => context.read<DashboardBloc>().add(const RefreshDashboardEvent()),
      );
    }

    final stats = state.stats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeroRevenueCard(stats),
        const SizedBox(height: 16),
        _buildQuickActionsRow(context),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: KPICard(
                title: 'Received',
                amount: CurrencyFormatter.formatCompact(stats.totalPaid),
                subtitle: '${stats.paidInvoicesCount} Paid',
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.success,
                onTap: () => appNavigationMethods.pushNavigation(
                  context,
                  const InvoiceListScreen(initialFilter: InvoiceStatus.paid),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KPICard(
                title: 'Pending',
                amount: CurrencyFormatter.formatCompact(stats.totalPending),
                subtitle: '${stats.unpaidInvoicesCount} Unpaid',
                icon: Icons.schedule_rounded,
                iconColor: AppColors.warning,
                onTap: () => appNavigationMethods.pushNavigation(
                  context,
                  const InvoiceListScreen(initialFilter: InvoiceStatus.unpaid),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (stats.totalOverdue > 0) ...[
          _buildOverdueAlertCard(context, stats),
          const SizedBox(height: 20),
        ] else
          const SizedBox(height: 12),
        if (stats.revenueChartData.isNotEmpty) ...[
          _buildRevenueChartCard(stats.revenueChartData),
          const SizedBox(height: 24),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Invoices', style: AppTypography.headingSmall),
            TextButton(
              onPressed: () {
                if (onViewAllInvoices != null) {
                  onViewAllInvoices!();
                } else {
                  appNavigationMethods.pushNavigation(context, const InvoiceListScreen());
                }
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (stats.recentInvoices.isEmpty)
          EmptyStateView(
            title: 'No Invoices Yet',
            description: 'Create your first professional GST or non-GST invoice in seconds.',
            icon: Icons.receipt_long_outlined,
            actionLabel: 'Create Invoice',
            onAction: () => _openCreateInvoice(context),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.recentInvoices.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _buildInvoiceListTile(context, stats.recentInvoices[index]),
          ),
        const SizedBox(height: 32),
      ],
    );
  }

  Future<void> _openCreateInvoice(BuildContext context) async {
    final bloc = context.read<DashboardBloc>();
    await appNavigationMethods.pushNavigation(context, const CreateInvoiceWizardScreen());
    if (context.mounted) {
      bloc.add(const RefreshDashboardEvent());
    }
  }

  Widget _buildHeroRevenueCard(DashboardStats stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: AppDimensions.roundedLg,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Revenue',
                style: AppTypography.labelMedium.copyWith(color: Colors.white70),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: AppDimensions.roundedFull,
                ),
                child: Text(
                  '${stats.totalInvoicesCount} Invoices',
                  style: AppTypography.labelSmall.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(stats.totalSales),
            style: AppTypography.displayLarge.copyWith(color: Colors.white, fontSize: 28),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 16, color: Colors.greenAccent[200]),
              const SizedBox(width: 6),
              Text(
                'Active Financial Period',
                style: AppTypography.bodySmall.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _QuickActionButton(
          icon: Icons.add_circle_outline_rounded,
          label: 'New Invoice',
          color: AppColors.primary,
          onTap: () => _openCreateInvoice(context),
        ),
        _QuickActionButton(
          icon: Icons.person_add_alt_1_outlined,
          label: '+ Customer',
          color: AppColors.secondary,
          onTap: () async {
            final bloc = context.read<DashboardBloc>();
            await CustomerFormBottomSheet.show(context);
            if (context.mounted) {
              bloc.add(const RefreshDashboardEvent());
            }
          },
        ),
        _QuickActionButton(
          icon: Icons.inventory_2_outlined,
          label: 'Catalog',
          color: AppColors.accent,
          onTap: () => appNavigationMethods.pushNavigation(context, const ItemListScreen()),
        ),
        _QuickActionButton(
          icon: Icons.analytics_outlined,
          label: 'Reports',
          color: AppColors.success,
          onTap: () => appNavigationMethods.pushNavigation(context, const ReportsScreen()),
        ),
      ],
    );
  }

  Widget _buildOverdueAlertCard(BuildContext context, DashboardStats stats) {
    return InkWell(
      onTap: () => appNavigationMethods.pushNavigation(
        context,
        const InvoiceListScreen(initialFilter: InvoiceStatus.overdue),
      ),
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.errorDark, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overdue Alert (${stats.overdueInvoicesCount} Invoices)',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.errorDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${CurrencyFormatter.format(stats.totalOverdue)} pending past due date.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.errorDark),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.errorDark),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChartCard(List<MonthlyRevenue> chartData) {
    final maxRevenue = chartData.fold<double>(0.0, (max, e) => e.revenue > max ? e.revenue : max);
    final maxY = (maxRevenue * 1.25).clamp(1000.0, double.infinity);

    return Container(
      padding: AppDimensions.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Analytics', style: AppTypography.headingSmall),
          const SizedBox(height: 4),
          Text(
            'Monthly billing growth',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 3,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.borderSubtle,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (val, _) => Text(
                        CurrencyFormatter.formatCompact(val).replaceAll('₹', ''),
                        style: AppTypography.labelSmall.copyWith(fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < chartData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              chartData[idx].month,
                              style: AppTypography.labelSmall.copyWith(fontSize: 10),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                barGroups: chartData.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.revenue,
                        color: AppColors.primary,
                        width: 14,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceListTile(BuildContext context, InvoiceModel invoice) {
    final InvoiceStatusType badgeStatus;
    switch (invoice.status) {
      case InvoiceStatus.paid:
        badgeStatus = InvoiceStatusType.paid;
        break;
      case InvoiceStatus.partiallyPaid:
        badgeStatus = InvoiceStatusType.partiallyPaid;
        break;
      case InvoiceStatus.unpaid:
        badgeStatus = InvoiceStatusType.unpaid;
        break;
      case InvoiceStatus.overdue:
        badgeStatus = InvoiceStatusType.overdue;
        break;
      case InvoiceStatus.draft:
        badgeStatus = InvoiceStatusType.draft;
        break;
      case InvoiceStatus.cancelled:
        badgeStatus = InvoiceStatusType.cancelled;
        break;
    }

    return InkWell(
      onTap: () async {
        final bloc = context.read<DashboardBloc>();
        await appNavigationMethods.pushNavigation(
          context,
          InvoiceDetailScreen(invoiceId: invoice.id),
        );
        if (context.mounted && constant.isHomeChanged) {
          constant.isHomeChanged = false;
          bloc.add(const RefreshDashboardEvent());
        }
      },
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: AppDimensions.roundedSm,
              ),
              child: const Icon(Icons.description_outlined, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.customer.companyName ?? invoice.customer.name,
                    style: AppTypography.headingSmall.copyWith(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${invoice.invoiceNumber} • ${DateFormatter.format(invoice.invoiceDate)}',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(invoice.grandTotal),
                  style: AppTypography.currencySmall,
                ),
                const SizedBox(height: 4),
                StatusBadge(status: badgeStatus),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedMd,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
