import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../../../AppWidgets/status_badge.dart';
import '../../Payments/data/repo/payment_repository.dart';
import '../../Payments/view/widgets/record_payment_bottom_sheet.dart';
import '../bloc/invoice_detail/invoice_detail_bloc.dart';
import '../bloc/invoice_detail/invoice_detail_event.dart';
import '../bloc/invoice_detail/invoice_detail_state.dart';
import '../data/model/invoice_model.dart';
import '../data/repo/invoice_repository.dart';
import 'invoice_preview_screen.dart';

class InvoiceDetailScreen extends StatelessWidget {
  final int invoiceId;
  final InvoiceRepository? repository;

  const InvoiceDetailScreen({super.key, required this.invoiceId, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvoiceDetailBloc(repository: repository ?? InvoiceRepository())
        ..add(LoadInvoiceDetailEvent(invoiceId)),
      child: _InvoiceDetailView(invoiceId: invoiceId, repository: repository),
    );
  }
}

class _InvoiceDetailView extends StatelessWidget {
  final int invoiceId;
  final InvoiceRepository? repository;

  const _InvoiceDetailView({required this.invoiceId, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
      listenWhen: (prev, curr) => curr.status != prev.status,
      listener: (context, state) {
        if (state.status == InvoiceDetailStatus.deleted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice deleted')));
          appNavigationMethods.goBack(context);
        } else if (state.status == InvoiceDetailStatus.failure &&
            state.invoice != null &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<InvoiceDetailBloc>().add(const ClearInvoiceDetailFeedbackEvent());
        }
      },
      builder: (context, state) {
        final invoice = state.invoice;

        if (state.isLoading && invoice == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Invoice Details'),
            body: const ListShimmerBuilderWidget(itemCount: 4),
          );
        }

        if (state.status == InvoiceDetailStatus.failure && invoice == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Invoice Details'),
            body: Center(child: Text(state.errorMessage ?? 'Invoice not found')),
          );
        }

        if (invoice == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Invoice Details'),
            body: const Center(child: Text('Invoice not found')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(
            context: context,
            title: invoice.invoiceNumber,
            actions: [
              IconButton(
                tooltip: 'PDF Preview',
                icon: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.primary),
                onPressed: () => appNavigationMethods.pushNavigation(
                  context,
                  InvoicePreviewScreen(invoiceId: invoice.id, repository: repository),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'delete') {
                    final bloc = context.read<InvoiceDetailBloc>();
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Invoice'),
                        content: const Text('Are you sure you want to delete this invoice?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: TextButton.styleFrom(foregroundColor: AppColors.error),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      bloc.add(DeleteDetailInvoiceEvent(invoice.id));
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Invoice', style: TextStyle(color: AppColors.error)),
                  ),
                ],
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
                    color: AppColors.surface,
                    borderRadius: AppDimensions.roundedLg,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Grand Total', style: AppTypography.labelMedium),
                          StatusBadge(status: _mapStatus(invoice.status)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(CurrencyFormatter.format(invoice.grandTotal), style: AppTypography.currencyLarge),
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Invoice Date', style: AppTypography.bodySmall),
                              Text(DateFormatter.format(invoice.invoiceDate), style: AppTypography.labelLarge),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Balance Due', style: AppTypography.bodySmall),
                              Text(
                                CurrencyFormatter.format(invoice.balanceDue),
                                style: AppTypography.currencySmall.copyWith(
                                  color: invoice.balanceDue > 0 ? AppColors.errorDark : AppColors.successDark,
                                ),
                              ),
                            ],
                          ),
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
                      Text('Billed To', style: AppTypography.labelSmall),
                      const SizedBox(height: 4),
                      Text(invoice.customer.companyName ?? invoice.customer.name, style: AppTypography.headingSmall),
                      Text(invoice.customer.phone, style: AppTypography.bodySmall),
                      if (invoice.customer.gstin != null && invoice.customer.gstin!.isNotEmpty)
                        Text('GSTIN: ${invoice.customer.gstin}', style: AppTypography.bodySmall),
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
                      Text('Line Items (${invoice.items.length})', style: AppTypography.headingSmall),
                      const Divider(height: 20),
                      ...invoice.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.description, style: AppTypography.labelLarge),
                                    Text(
                                      '${item.quantity} x ${CurrencyFormatter.format(item.rate)} | GST ${item.taxRate.toStringAsFixed(0)}%',
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(CurrencyFormatter.format(item.totalAmount), style: AppTypography.currencySmall),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (invoice.balanceDue > 0)
                  AppButton(
                    label: 'Record Payment',
                    icon: Icons.payments_outlined,
                    onPressed: () async {
                      final bloc = context.read<InvoiceDetailBloc>();
                      final updated = await RecordPaymentBottomSheet.show(
                        context,
                        invoice,
                        repository: repository != null ? PaymentRepository(invoiceRepository: repository) : null,
                      );
                      if (updated != null && context.mounted) {
                        bloc.add(LoadInvoiceDetailEvent(invoice.id));
                      }
                    },
                  ),
                if (invoice.balanceDue > 0) const SizedBox(height: 12),
                AppButton(
                  label: 'View / Download PDF',
                  icon: Icons.picture_as_pdf,
                  variant: ButtonVariant.outline,
                  onPressed: () => appNavigationMethods.pushNavigation(
                    context,
                    InvoicePreviewScreen(invoiceId: invoice.id, repository: repository),
                  ),
                ),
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
