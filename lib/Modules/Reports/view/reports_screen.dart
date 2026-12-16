import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/kpi_card.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/custom_shimmer_widget.dart';
import '../bloc/reports_bloc.dart';
import '../bloc/reports_event.dart';
import '../bloc/reports_state.dart';
import '../data/model/report_filter.dart';
import '../data/repo/reports_repository.dart';

class ReportsScreen extends StatelessWidget {
  final ReportsRepository? repository;

  const ReportsScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportsBloc(repository: repository ?? ReportsRepository())..add(const InitializeReportsEvent()),
      child: const _ReportsView(),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReportsBloc, ReportsState>(
      listenWhen: (prev, curr) => curr.shareText != null || (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.shareText != null) {
          SharePlus.instance.share(ShareParams(text: state.shareText!, subject: state.shareSubject));
          context.read<ReportsBloc>().add(const ClearReportsShareEvent());
        } else if (state.errorMessage != null && state.reportData != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<ReportsBloc>().add(const ClearReportsShareEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBarBuilder(
          context: context,
          title: 'Reports & Analytics',
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Share Financial Summary',
              onPressed: () => context.read<ReportsBloc>().add(const ShareReportSummaryEvent()),
            ),
          ],
        ),
        body: ResponsiveWrapper(
          maxWidth: 1000,
          child: BlocBuilder<ReportsBloc, ReportsState>(
            builder: (context, state) {
              final filter = state.filter;
              return ListView(
                padding: AppDimensions.pagePadding,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildDateChip(
                          context,
                          label: 'This Month',
                          isSelected: filter.preset == ReportDateRangePreset.thisMonth,
                          preset: ReportDateRangePreset.thisMonth,
                        ),
                        const SizedBox(width: 8),
                        _buildDateChip(
                          context,
                          label: 'This Week',
                          isSelected: filter.preset == ReportDateRangePreset.thisWeek,
                          preset: ReportDateRangePreset.thisWeek,
                        ),
                        const SizedBox(width: 8),
                        _buildDateChip(
                          context,
                          label: 'Fiscal Year',
                          isSelected: filter.preset == ReportDateRangePreset.thisFiscalYear,
                          preset: ReportDateRangePreset.thisFiscalYear,
                        ),
                        const SizedBox(width: 8),
                        _buildDateChip(
                          context,
                          label: 'This Quarter',
                          isSelected: filter.preset == ReportDateRangePreset.thisQuarter,
                          preset: ReportDateRangePreset.thisQuarter,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Showing data from ${DateFormatter.format(filter.startDate)} to ${DateFormatter.format(filter.endDate)}',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppDimensions.lg),
                  if (state.isLoading)
                    const Column(
                      children: [
                        CustomShimmerWidget(width: double.infinity, height: 110),
                        SizedBox(height: 16),
                        CustomShimmerWidget(width: double.infinity, height: 220),
                      ],
                    )
                  else if (state.status == ReportsStatus.failure && state.reportData == null)
                    Center(child: Text(state.errorMessage ?? 'Error loading report'))
                  else if (state.reportData != null)
                    _buildReportBody(context, state.reportData!),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildReportBody(BuildContext context, ComprehensiveReportData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: KPICard(
                title: 'Total Invoiced',
                amount: CurrencyFormatter.formatCompact(data.grossSales),
                subtitle: '${data.totalInvoices} Invoices',
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppDimensions.md),
            Expanded(
              child: KPICard(
                title: 'GST Collected',
                amount: CurrencyFormatter.formatCompact(data.totalTaxCollected),
                subtitle: 'Tax liability',
                icon: Icons.account_balance_wallet_outlined,
                iconColor: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.md),
        Row(
          children: [
            Expanded(
              child: KPICard(
                title: 'Received',
                amount: CurrencyFormatter.formatCompact(data.totalCollected),
                subtitle: '${data.paidInvoices} Fully Paid',
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.successDark,
              ),
            ),
            const SizedBox(width: AppDimensions.md),
            Expanded(
              child: KPICard(
                title: 'Outstanding',
                amount: CurrencyFormatter.formatCompact(data.totalOutstanding),
                subtitle: '${data.overdueInvoices} Overdue',
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.errorDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.xl),
        _buildChartSection(data),
        const SizedBox(height: AppDimensions.xl),
        _buildTaxBreakdownCard(data),
        const SizedBox(height: AppDimensions.xl),
        _buildCustomerReceivablesSection(data),
        const SizedBox(height: AppDimensions.xl),
        AppButton(
          label: 'Export Invoices to CSV (Excel)',
          icon: Icons.download_rounded,
          variant: ButtonVariant.outline,
          onPressed: () => context.read<ReportsBloc>().add(const ExportReportCsvEvent()),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildDateChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required ReportDateRangePreset preset,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => context.read<ReportsBloc>().add(SelectReportPresetEvent(preset)),
      selectedColor: AppColors.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        fontSize: 13,
      ),
      backgroundColor: AppColors.surface,
      side: BorderSide(color: isSelected ? AppColors.primaryLight : AppColors.border),
    );
  }

  Widget _buildChartSection(ComprehensiveReportData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monthly Revenue Trend', style: AppTypography.headingSmall),
                Text('Last 5 Months', style: AppTypography.bodySmall),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 1000000,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.darkSurface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '₹${(rod.toY / 1000).toStringAsFixed(0)}k',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < data.salesTrend.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(data.salesTrend[idx].label, style: AppTypography.labelSmall),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: data.salesTrend.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.sales,
                          gradient: AppColors.primaryGradient,
                          width: 24,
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
      ),
    );
  }

  Widget _buildTaxBreakdownCard(ComprehensiveReportData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GST Tax Breakdown Summary', style: AppTypography.headingSmall),
            const SizedBox(height: 12),
            _buildTaxRow('Gross Taxable Value', CurrencyFormatter.format(data.totalTaxable)),
            const Divider(height: 16),
            _buildTaxRow('CGST (Central Tax)', CurrencyFormatter.format(data.totalCgst)),
            _buildTaxRow('SGST (State Tax)', CurrencyFormatter.format(data.totalSgst)),
            _buildTaxRow('IGST (Integrated Tax)', CurrencyFormatter.format(data.totalIgst)),
            const Divider(height: 16),
            _buildTaxRow(
              'Total GST Liability',
              CurrencyFormatter.format(data.totalTaxCollected),
              isBold: true,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaxRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(fontWeight: isBold ? FontWeight.w700 : FontWeight.w400),
          ),
          Text(
            value,
            style: AppTypography.currencyMedium.copyWith(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerReceivablesSection(ComprehensiveReportData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer Receivables Aging', style: AppTypography.headingSmall),
            const SizedBox(height: 12),
            ...data.customerReceivables.map((c) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.companyName ?? c.customerName, style: AppTypography.labelLarge),
                          Text('Billed: ${CurrencyFormatter.format(c.totalSales)}', style: AppTypography.bodySmall),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.format(c.outstandingAmount),
                          style: AppTypography.currencyMedium.copyWith(
                            fontSize: 14,
                            color: c.outstandingAmount > 0 ? AppColors.error : AppColors.successDark,
                          ),
                        ),
                        Text(
                          c.outstandingAmount > 0 ? '${c.overdueInvoicesCount} overdue' : 'Settled',
                          style: AppTypography.labelSmall.copyWith(
                            color: c.outstandingAmount > 0 ? AppColors.errorDark : AppColors.successDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
