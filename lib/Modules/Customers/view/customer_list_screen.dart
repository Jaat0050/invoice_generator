import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../bloc/customer_list/customer_list_bloc.dart';
import '../bloc/customer_list/customer_list_event.dart';
import '../bloc/customer_list/customer_list_state.dart';
import '../data/model/customer_model.dart';
import '../data/repo/customer_repository.dart';
import 'customer_detail_screen.dart';
import 'customer_form_screen.dart';

class CustomerListScreen extends StatefulWidget {
  final CustomerRepository? repository;
  final ValueNotifier<int>? refreshTrigger;

  const CustomerListScreen({super.key, this.repository, this.refreshTrigger});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  late final CustomerListBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = CustomerListBloc(repository: widget.repository ?? CustomerRepository())
      ..add(const InitializeCustomersEvent());
    widget.refreshTrigger?.addListener(_onExternalRefresh);
  }

  void _onExternalRefresh() {
    _bloc.add(const RefreshCustomersEvent());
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
      child: _CustomerListView(repository: widget.repository),
    );
  }
}

class _CustomerListView extends StatefulWidget {
  final CustomerRepository? repository;

  const _CustomerListView({this.repository});

  @override
  State<_CustomerListView> createState() => _CustomerListViewState();
}

class _CustomerListViewState extends State<_CustomerListView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Customers', style: AppTypography.headingMedium),
        actions: [
          IconButton(
            tooltip: 'Add Customer',
            icon: const Icon(Icons.person_add_alt_1_outlined, color: AppColors.primary),
            onPressed: () async {
              final bloc = context.read<CustomerListBloc>();
              final added = await appNavigationMethods.pushNavigation<CustomerModel>(
                context,
                CustomerFormScreen(repository: widget.repository),
              );
              if (added != null && context.mounted) {
                bloc.add(const RefreshCustomersEvent());
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveWrapper(
        maxWidth: 1000,
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {});
                  context.read<CustomerListBloc>().add(SearchCustomersEvent(val));
                },
                decoration: InputDecoration(
                  hintText: 'Search by name, company or phone...',
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear Search',
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            context.read<CustomerListBloc>().add(const SearchCustomersEvent(''));
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<CustomerListBloc, CustomerListState>(
                builder: (context, state) {
                  if (state.isLoading && state.customers.isEmpty) {
                    return const ListShimmerBuilderWidget();
                  }

                  if (state.status == CustomerListStatus.failure && state.customers.isEmpty) {
                    return EmptyStateView(
                      title: 'Error Loading Customers',
                      description: state.errorMessage ?? 'Unable to fetch customers.',
                      icon: Icons.error_outline,
                      actionLabel: 'Retry',
                      onAction: () => context.read<CustomerListBloc>().add(const RefreshCustomersEvent()),
                    );
                  }

                  if (state.customers.isEmpty) {
                    return EmptyStateView(
                      title: 'No Customers Found',
                      description: state.searchQuery.isEmpty
                          ? 'Add your clients to quickly generate GST invoices and track receivables.'
                          : 'No customers match "${state.searchQuery}".',
                      icon: Icons.people_outline_rounded,
                      actionLabel: state.searchQuery.isEmpty ? 'Add Customer' : null,
                      onAction: () async {
                        final bloc = context.read<CustomerListBloc>();
                        final added = await appNavigationMethods.pushNavigation<CustomerModel>(
                          context,
                          CustomerFormScreen(repository: widget.repository),
                        );
                        if (added != null && context.mounted) {
                          bloc.add(const RefreshCustomersEvent());
                        }
                      },
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<CustomerListBloc>().add(const RefreshCustomersEvent());
                    },
                    child: ListView.separated(
                      padding: AppDimensions.pagePadding,
                      itemCount: state.customers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final customer = state.customers[index];
                        return _CustomerCard(
                          customer: customer,
                          onTap: () async {
                            final bloc = context.read<CustomerListBloc>();
                            await appNavigationMethods.pushNavigation(
                              context,
                              CustomerDetailScreen(
                                customerId: customer.id,
                                repository: widget.repository,
                              ),
                            );
                            if (context.mounted) {
                              bloc.add(const RefreshCustomersEvent());
                            }
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final VoidCallback onTap;

  const _CustomerCard({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final displayTitle = customer.companyName ?? customer.name;
    final hasDue = customer.outstandingAmount > 0;
    final initials = displayTitle
        .split(' ')
        .take(2)
        .map((e) => e.isNotEmpty ? e[0] : '')
        .join()
        .toUpperCase();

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
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primaryContainer,
              child: Text(
                initials,
                style: AppTypography.labelLarge.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle,
                    style: AppTypography.headingSmall.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${customer.name} • ${customer.phone}',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  if (customer.gstin != null && customer.gstin!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'GSTIN: ${customer.gstin}',
                        style: AppTypography.labelSmall.copyWith(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  hasDue ? 'Receivable' : 'Settled',
                  style: AppTypography.labelSmall.copyWith(
                    color: hasDue ? AppColors.warningDark : AppColors.successDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.format(customer.outstandingAmount),
                  style: AppTypography.currencySmall.copyWith(
                    color: hasDue ? AppColors.warningDark : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
