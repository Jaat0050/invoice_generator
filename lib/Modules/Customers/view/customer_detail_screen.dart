import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../../../AppWidgets/status_badge.dart';
import '../../Invoices/data/model/invoice_model.dart';
import '../../Invoices/view/invoice_detail_screen.dart';
import '../bloc/customer_detail/customer_detail_bloc.dart';
import '../bloc/customer_detail/customer_detail_event.dart';
import '../bloc/customer_detail/customer_detail_state.dart';
import '../data/model/customer_model.dart';
import '../data/repo/customer_repository.dart';
import 'customer_form_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  final int customerId;
  final CustomerRepository? repository;

  const CustomerDetailScreen({super.key, required this.customerId, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerDetailBloc(repository: repository ?? CustomerRepository())
        ..add(LoadCustomerDetailEvent(customerId)),
      child: _CustomerDetailView(customerId: customerId, repository: repository),
    );
  }
}

class _CustomerDetailView extends StatelessWidget {
  final int customerId;
  final CustomerRepository? repository;

  const _CustomerDetailView({required this.customerId, this.repository});

  void _shareStatement(CustomerModel customer) {
    final statement =
        '''
*Account Statement - ${customer.companyName ?? customer.name}*
Total Sales: ${CurrencyFormatter.format(customer.totalSales)}
Total Paid: ${CurrencyFormatter.format(customer.totalPaid)}
*Pending Balance: ${CurrencyFormatter.format(customer.outstandingAmount)}*

Please let us know if you need copies of pending invoices.
Generated via Invoicify
''';
    SharePlus.instance.share(
      ShareParams(
        text: statement,
        subject: 'Statement for ${customer.companyName ?? customer.name}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomerDetailBloc, CustomerDetailState>(
      builder: (context, state) {
        final customer = state.customer;

        if (state.isLoading && customer == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Customer Details'),
            body: const ListShimmerBuilderWidget(itemCount: 4),
          );
        }

        if (state.status == CustomerDetailStatus.failure || customer == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Customer Details'),
            body: Center(child: Text(state.errorMessage ?? 'Customer not found')),
          );
        }

        final displayTitle = customer.companyName ?? customer.name;
        final customerInvoices = state.invoices;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(
            context: context,
            title: displayTitle,
            actions: [
              IconButton(
                tooltip: 'Edit Customer',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final bloc = context.read<CustomerDetailBloc>();
                  final updated = await appNavigationMethods.pushNavigation<CustomerModel>(
                    context,
                    CustomerFormScreen(customerToEdit: customer, repository: repository),
                  );
                  if (updated != null && context.mounted) {
                    bloc.add(LoadCustomerDetailEvent(customerId));
                  }
                },
              ),
              IconButton(
                tooltip: 'Share Statement',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => _shareStatement(customer),
              ),
            ],
          ),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: ListView(
              padding: AppDimensions.pagePadding,
              children: [
                Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: AppDimensions.roundedLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customer Ledger Summary', style: AppTypography.labelMedium.copyWith(color: Colors.white70)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _LedgerMetric('Total Sales', CurrencyFormatter.format(customer.totalSales)),
                          _LedgerMetric('Paid', CurrencyFormatter.format(customer.totalPaid)),
                          _LedgerMetric('Pending', CurrencyFormatter.format(customer.outstandingAmount)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: AppDimensions.cardPadding,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Contact & Tax Details', style: AppTypography.headingSmall),
                      const SizedBox(height: 12),
                      _InfoRow(Icons.person_outline, customer.name),
                      _InfoRow(Icons.phone_outlined, customer.phone),
                      if (customer.email != null) _InfoRow(Icons.email_outlined, customer.email!),
                      if (customer.gstin != null && customer.gstin!.isNotEmpty)
                        _InfoRow(Icons.receipt_outlined, 'GSTIN: ${customer.gstin}'),
                      if (customer.billingAddress != null)
                        _InfoRow(
                          Icons.location_on_outlined,
                          '${customer.billingAddress}, ${customer.billingCity ?? ''}, ${customer.billingState}',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Invoice History (${customerInvoices.length})', style: AppTypography.headingSmall),
                const SizedBox(height: 12),
                if (customerInvoices.isEmpty)
                  const EmptyStateView(
                    title: 'No Invoices Yet',
                    description: 'No invoices have been billed to this customer.',
                    icon: Icons.receipt_long_outlined,
                  )
                else
                  ...customerInvoices.map((inv) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(inv.invoiceNumber, style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                        subtitle: Text('${DateFormatter.format(inv.invoiceDate)} • Due: ${CurrencyFormatter.format(inv.balanceDue)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(CurrencyFormatter.format(inv.grandTotal), style: AppTypography.currencySmall),
                            const SizedBox(height: 4),
                            StatusBadge(status: _mapStatus(inv.status)),
                          ],
                        ),
                        onTap: () => appNavigationMethods.pushNavigation(
                          context,
                          InvoiceDetailScreen(invoiceId: inv.id),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  InvoiceStatusType _mapStatus(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.paid:
        return InvoiceStatusType.paid;
      case InvoiceStatus.partiallyPaid:
        return InvoiceStatusType.partiallyPaid;
      case InvoiceStatus.unpaid:
        return InvoiceStatusType.unpaid;
      case InvoiceStatus.overdue:
        return InvoiceStatusType.overdue;
      case InvoiceStatus.draft:
        return InvoiceStatusType.draft;
      case InvoiceStatus.cancelled:
        return InvoiceStatusType.cancelled;
    }
  }
}

class _LedgerMetric extends StatelessWidget {
  final String label;
  final String value;

  const _LedgerMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelSmall.copyWith(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.headingSmall.copyWith(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTypography.bodyMedium)),
        ],
      ),
    );
  }
}
