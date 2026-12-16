import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../../../AppWidgets/status_badge.dart';
import '../bloc/invoice_list/invoice_list_bloc.dart';
import '../bloc/invoice_list/invoice_list_event.dart';
import '../bloc/invoice_list/invoice_list_state.dart';
import '../data/model/invoice_model.dart';
import '../data/repo/invoice_repository.dart';
import 'create_invoice_wizard_screen.dart';
import 'invoice_detail_screen.dart';
import 'invoice_preview_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  final InvoiceStatus? initialFilter;
  final InvoiceRepository? repository;
  final ValueNotifier<int>? refreshTrigger;

  const InvoiceListScreen({
    super.key,
    this.initialFilter,
    this.repository,
    this.refreshTrigger,
  });

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  late final InvoiceListBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = InvoiceListBloc(repository: widget.repository ?? InvoiceRepository())
      ..add(InitializeInvoicesEvent(initialFilter: widget.initialFilter));
    widget.refreshTrigger?.addListener(_onExternalRefresh);
  }

  void _onExternalRefresh() {
    _bloc.add(const RefreshInvoicesEvent());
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
      child: _InvoiceListView(repository: widget.repository),
    );
  }
}

class _InvoiceListView extends StatefulWidget {
  final InvoiceRepository? repository;

  const _InvoiceListView({this.repository});

  @override
  State<_InvoiceListView> createState() => _InvoiceListViewState();
}

class _InvoiceListViewState extends State<_InvoiceListView> {
  bool _showSearchBar = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, InvoiceModel invoice) async {
    final bloc = context.read<InvoiceListBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text(
          'Are you sure you want to delete invoice ${invoice.invoiceNumber}? This action cannot be undone.',
        ),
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
      bloc.add(DeleteInvoiceEvent(invoice.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InvoiceListBloc, InvoiceListState>(
      listenWhen: (prev, curr) =>
          curr.successMessage != null || (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.successMessage!)));
          context.read<InvoiceListBloc>().add(const ClearInvoiceListFeedbackEvent());
        } else if (state.errorMessage != null && state.allInvoices.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<InvoiceListBloc>().add(const ClearInvoiceListFeedbackEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: _showSearchBar
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (q) => context.read<InvoiceListBloc>().add(SearchInvoicesEvent(q)),
                  decoration: const InputDecoration(
                    hintText: 'Search invoice # or client...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                )
              : Text('Invoices', style: AppTypography.headingMedium),
          actions: [
            IconButton(
              tooltip: _showSearchBar ? 'Close Search' : 'Search Invoices',
              icon: Icon(_showSearchBar ? Icons.close_rounded : Icons.search_rounded),
              onPressed: () {
                setState(() {
                  _showSearchBar = !_showSearchBar;
                  if (!_showSearchBar) {
                    _searchController.clear();
                    context.read<InvoiceListBloc>().add(const SearchInvoicesEvent(''));
                  }
                });
              },
            ),
            IconButton(
              tooltip: 'Create Invoice',
              icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
              onPressed: () async {
                final bloc = context.read<InvoiceListBloc>();
                await appNavigationMethods.pushNavigation(
                  context,
                  CreateInvoiceWizardScreen(invoiceRepository: widget.repository),
                );
                if (context.mounted) {
                  bloc.add(const RefreshInvoicesEvent());
                }
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: BlocBuilder<InvoiceListBloc, InvoiceListState>(
          builder: (context, state) {
            final invoices = state.filteredInvoices;

            return ResponsiveWrapper(
              maxWidth: 1000,
              child: Column(
                children: [
                  Container(
                    color: AppColors.surface,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            selected: state.selectedFilter == null,
                            onSelected: () =>
                                context.read<InvoiceListBloc>().add(const ChangeInvoiceFilterEvent(null)),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Paid',
                            selected: state.selectedFilter == InvoiceStatus.paid,
                            onSelected: () => context
                                .read<InvoiceListBloc>()
                                .add(const ChangeInvoiceFilterEvent(InvoiceStatus.paid)),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Partial',
                            selected: state.selectedFilter == InvoiceStatus.partiallyPaid,
                            onSelected: () => context
                                .read<InvoiceListBloc>()
                                .add(const ChangeInvoiceFilterEvent(InvoiceStatus.partiallyPaid)),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Unpaid',
                            selected: state.selectedFilter == InvoiceStatus.unpaid,
                            onSelected: () => context
                                .read<InvoiceListBloc>()
                                .add(const ChangeInvoiceFilterEvent(InvoiceStatus.unpaid)),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Overdue',
                            selected: state.selectedFilter == InvoiceStatus.overdue,
                            onSelected: () => context
                                .read<InvoiceListBloc>()
                                .add(const ChangeInvoiceFilterEvent(InvoiceStatus.overdue)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (state.isLoading && state.allInvoices.isEmpty) {
                          return const ListShimmerBuilderWidget();
                        }

                        if (state.status == InvoiceListStatus.failure && state.allInvoices.isEmpty) {
                          return EmptyStateView(
                            title: 'Error Loading Invoices',
                            description: state.errorMessage ?? 'Unable to load invoices.',
                            icon: Icons.error_outline,
                            actionLabel: 'Retry',
                            onAction: () =>
                                context.read<InvoiceListBloc>().add(const RefreshInvoicesEvent()),
                          );
                        }

                        if (invoices.isEmpty) {
                          return EmptyStateView(
                            title: 'No Invoices Found',
                            description: state.selectedFilter == null
                                ? 'Create a new GST or non-GST invoice to get started.'
                                : 'No invoices match the selected filter.',
                            icon: Icons.receipt_long_outlined,
                            actionLabel: 'Create Invoice',
                            onAction: () async {
                              final bloc = context.read<InvoiceListBloc>();
                              await appNavigationMethods.pushNavigation(
                                context,
                                CreateInvoiceWizardScreen(invoiceRepository: widget.repository),
                              );
                              if (context.mounted) {
                                bloc.add(const RefreshInvoicesEvent());
                              }
                            },
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: () async {
                            context.read<InvoiceListBloc>().add(const RefreshInvoicesEvent());
                          },
                          child: ListView.separated(
                            padding: AppDimensions.pagePadding,
                            itemCount: invoices.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final inv = invoices[index];
                              return _InvoiceCard(
                                invoice: inv,
                                onTap: () async {
                                  final bloc = context.read<InvoiceListBloc>();
                                  await appNavigationMethods.pushNavigation(
                                    context,
                                    InvoiceDetailScreen(
                                      invoiceId: inv.id,
                                      repository: widget.repository,
                                    ),
                                  );
                                  if (context.mounted) {
                                    bloc.add(const RefreshInvoicesEvent());
                                  }
                                },
                                onViewPdf: () => appNavigationMethods.pushNavigation(
                                  context,
                                  InvoicePreviewScreen(
                                    invoiceId: inv.id,
                                    repository: widget.repository,
                                  ),
                                ),
                                onDelete: () => _confirmDelete(context, inv),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primaryContainer,
      labelStyle: AppTypography.labelMedium.copyWith(
        color: selected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      backgroundColor: AppColors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.roundedFull,
        side: BorderSide(color: selected ? AppColors.primary : Colors.transparent),
      ),
      showCheckmark: false,
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  final InvoiceModel invoice;
  final VoidCallback onTap;
  final VoidCallback onViewPdf;
  final VoidCallback onDelete;

  const _InvoiceCard({
    required this.invoice,
    required this.onTap,
    required this.onViewPdf,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice.customer.companyName ?? invoice.customer.name,
                        style: AppTypography.headingSmall.copyWith(fontSize: 15),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(CurrencyFormatter.format(invoice.grandTotal), style: AppTypography.currencySmall),
                    const SizedBox(height: 4),
                    StatusBadge(status: _mapStatus(invoice.status)),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textMuted),
                  onSelected: (val) {
                    if (val == 'preview') onViewPdf();
                    if (val == 'view') onTap();
                    if (val == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'view', child: Text('View Details')),
                    PopupMenuItem(value: 'preview', child: Text('View / Share PDF')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ],
            ),
            if (invoice.balanceDue > 0 && invoice.status != InvoiceStatus.unpaid) ...[
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Balance Due:', style: AppTypography.bodySmall),
                  Text(
                    CurrencyFormatter.format(invoice.balanceDue),
                    style: AppTypography.labelMedium.copyWith(color: AppColors.errorDark),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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
