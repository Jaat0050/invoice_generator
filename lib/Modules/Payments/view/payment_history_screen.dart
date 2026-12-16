import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/kpi_card.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';
import '../data/model/payment_model.dart';
import '../data/repo/payment_repository.dart';
import 'widgets/payment_receipt_dialog.dart';

class PaymentHistoryScreen extends StatelessWidget {
  final PaymentRepository? repository;

  const PaymentHistoryScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentBloc(repository: repository ?? PaymentRepository())..add(const InitializePaymentsEvent()),
      child: const _PaymentHistoryView(),
    );
  }
}

class _PaymentHistoryView extends StatelessWidget {
  const _PaymentHistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBarBuilder(context: context, title: 'Payment History'),
      body: BlocBuilder<PaymentBloc, PaymentState>(
        builder: (context, state) {
          final selectedFilter = state.methodFilter;
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    _buildFilterChip(
                      context,
                      label: 'All Modes',
                      isSelected: selectedFilter == null,
                      onSelected: () => context.read<PaymentBloc>().add(const FilterPaymentsByMethodEvent(null)),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'UPI',
                      isSelected: selectedFilter == PaymentMethod.upi,
                      onSelected: () =>
                          context.read<PaymentBloc>().add(const FilterPaymentsByMethodEvent(PaymentMethod.upi)),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'Bank Transfer',
                      isSelected: selectedFilter == PaymentMethod.bankTransfer,
                      onSelected: () => context
                          .read<PaymentBloc>()
                          .add(const FilterPaymentsByMethodEvent(PaymentMethod.bankTransfer)),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'Cash',
                      isSelected: selectedFilter == PaymentMethod.cash,
                      onSelected: () =>
                          context.read<PaymentBloc>().add(const FilterPaymentsByMethodEvent(PaymentMethod.cash)),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      label: 'Cheque',
                      isSelected: selectedFilter == PaymentMethod.cheque,
                      onSelected: () =>
                          context.read<PaymentBloc>().add(const FilterPaymentsByMethodEvent(PaymentMethod.cheque)),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: state.isLoading
                    ? const ListShimmerBuilderWidget(itemCount: 4, itemHeight: 90)
                    : state.status == PaymentStatus.failure
                        ? Center(child: Text(state.errorMessage ?? 'Error loading payments'))
                        : state.history.isEmpty
                            ? EmptyStateView(
                                title: 'No Payments Recorded',
                                description: 'Payments recorded against invoices will appear in this ledger.',
                                icon: Icons.payments_outlined,
                                actionLabel: 'Back',
                                onAction: () => appNavigationMethods.goBack(context),
                              )
                            : RefreshIndicator(
                                onRefresh: () async =>
                                    context.read<PaymentBloc>().add(const InitializePaymentsEvent()),
                                child: ListView(
                                  padding: AppDimensions.pagePadding,
                                  children: [
                                    KPICard(
                                      title: 'Total Filtered Collections',
                                      amount: CurrencyFormatter.format(
                                        state.history.fold<double>(0.0, (sum, item) => sum + item.payment.amount),
                                      ),
                                      subtitle: '${state.history.length} Transactions Settled',
                                      icon: Icons.account_balance_wallet_rounded,
                                      iconColor: AppColors.successDark,
                                    ),
                                    const SizedBox(height: 16),
                                    ...state.history.map((item) {
                                      return Card(
                                        margin: const EdgeInsets.only(bottom: 10),
                                        child: ListTile(
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          onTap: () {
                                            PaymentReceiptDialog.show(
                                              context,
                                              payment: item.payment,
                                              invoiceNumber: item.invoice.invoiceNumber,
                                              customerName: item.invoice.customer.companyName ?? item.invoice.customer.name,
                                            );
                                          },
                                          leading: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: AppColors.successLight,
                                              borderRadius: AppDimensions.roundedMd,
                                            ),
                                            child: const Icon(Icons.check_rounded, color: AppColors.successDark, size: 20),
                                          ),
                                          title: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.invoice.customer.companyName ?? item.invoice.customer.name,
                                                  style: AppTypography.labelLarge,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                CurrencyFormatter.format(item.payment.amount),
                                                style: AppTypography.currencyMedium.copyWith(
                                                  fontSize: 15,
                                                  color: AppColors.successDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('Inv #${item.invoice.invoiceNumber}', style: AppTypography.bodySmall),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.surfaceVariant,
                                                      borderRadius: AppDimensions.roundedSm,
                                                    ),
                                                    child: Text(
                                                      item.payment.method.name.toUpperCase(),
                                                      style: AppTypography.labelSmall.copyWith(fontSize: 10),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(DateFormatter.format(item.payment.paymentDate),
                                                  style: AppTypography.labelSmall),
                                            ],
                                          ),
                                          trailing: const Icon(
                                            Icons.chevron_right_rounded,
                                            color: AppColors.textMuted,
                                            size: 18,
                                          ),
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: 40),
                                  ],
                                ),
                              ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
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
}
