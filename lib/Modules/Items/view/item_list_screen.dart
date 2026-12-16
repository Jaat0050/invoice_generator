import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/empty_state_view.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../bloc/item_bloc.dart';
import '../bloc/item_event.dart';
import '../bloc/item_state.dart';
import '../data/model/item_model.dart';
import '../data/repo/item_repository.dart';

class ItemListScreen extends StatelessWidget {
  final ItemRepository? repository;

  const ItemListScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ItemBloc(repository: repository ?? ItemRepository())..add(const InitializeItemsEvent()),
      child: const _ItemListView(),
    );
  }
}

class _ItemListView extends StatelessWidget {
  const _ItemListView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ItemBloc, ItemState>(
      listenWhen: (prev, curr) =>
          curr.successMessage != null || (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.successMessage!)));
          context.read<ItemBloc>().add(const ClearItemFeedbackEvent());
        } else if (state.errorMessage != null && state.items.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<ItemBloc>().add(const ClearItemFeedbackEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBarBuilder(context: context, title: 'Items & Services'),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddItemModal(context),
          icon: const Icon(Icons.add_rounded),
          backgroundColor: AppColors.primary,
          label: const Text('Add Item'),
        ),
        body: ResponsiveWrapper(
          maxWidth: 1000,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: AppTextField(
                  hint: 'Search by item name, HSN/SAC, or SKU...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  onChanged: (val) => context.read<ItemBloc>().add(SearchItemsEvent(val)),
                ),
              ),
              Expanded(
                child: BlocBuilder<ItemBloc, ItemState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const ListShimmerBuilderWidget(itemCount: 5, itemHeight: 80);
                    }
                    if (state.status == ItemStatus.failure && state.items.isEmpty) {
                      return Center(child: Text(state.errorMessage ?? 'Error loading items'));
                    }
                    if (state.items.isEmpty) {
                      return EmptyStateView(
                        title: 'No Items in Catalog',
                        description: 'Add products and consulting services to speed up invoice creation.',
                        icon: Icons.inventory_2_outlined,
                        actionLabel: '+ Add First Item',
                        onAction: () => _showAddItemModal(context),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      itemCount: state.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _buildItemCard(state.items[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard(ItemModel item) {
    final isProduct = item.itemType == 'product';

    return Card(
      child: Padding(
        padding: AppDimensions.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isProduct ? AppColors.primaryContainer : const Color(0xFFF3E8FF),
                borderRadius: AppDimensions.roundedMd,
              ),
              child: Icon(
                isProduct ? Icons.devices_other_rounded : Icons.handshake_outlined,
                color: isProduct ? AppColors.primary : const Color(0xFF9333EA),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTypography.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    'HSN/SAC: ${item.hsnSac ?? "N/A"} • ${item.unit}  |  GST ${item.taxRate.toInt()}%',
                    style: AppTypography.bodySmall,
                  ),
                  if (item.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.description!,
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Text(CurrencyFormatter.format(item.rate), style: AppTypography.currencyMedium),
          ],
        ),
      ),
    );
  }

  void _showAddItemModal(BuildContext parentContext) {
    final nameCtrl = TextEditingController();
    final hsnCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    String unit = 'PCS';
    double taxRate = 18.0;
    const String itemType = 'product';
    final bloc = parentContext.read<ItemBloc>();

    showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Add New Catalog Item', style: AppTypography.headingMedium),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Item / Service Name',
                      hint: 'e.g. Graphic Design Retainer',
                      controller: nameCtrl,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(label: 'HSN / SAC Code', hint: 'e.g. 998314', controller: hsnCtrl),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Rate (₹)',
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                            controller: rateCtrl,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<double>(
                            value: taxRate,
                            decoration: const InputDecoration(labelText: 'GST Tax Slab'),
                            items: const [
                              DropdownMenuItem(value: 0.0, child: Text('0% (Exempt)')),
                              DropdownMenuItem(value: 5.0, child: Text('5%')),
                              DropdownMenuItem(value: 12.0, child: Text('12%')),
                              DropdownMenuItem(value: 18.0, child: Text('18% (Standard)')),
                              DropdownMenuItem(value: 28.0, child: Text('28%')),
                            ],
                            onChanged: (v) {
                              if (v != null) setModalState(() => taxRate = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: unit,
                            decoration: const InputDecoration(labelText: 'Unit'),
                            items: const [
                              DropdownMenuItem(value: 'PCS', child: Text('PCS')),
                              DropdownMenuItem(value: 'NOS', child: Text('NOS')),
                              DropdownMenuItem(value: 'HRS', child: Text('HRS')),
                              DropdownMenuItem(value: 'BOX', child: Text('BOX')),
                              DropdownMenuItem(value: 'KGS', child: Text('KGS')),
                              DropdownMenuItem(value: 'MTR', child: Text('MTR')),
                              DropdownMenuItem(value: 'PER', child: Text('PER')),
                              DropdownMenuItem(value: 'PAIR', child: Text('PAIR')),
                            ],
                            onChanged: (v) {
                              if (v != null) setModalState(() => unit = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: 'Save Item',
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Please enter an item or service name.')),
                          );
                          return;
                        }
                        final rate = double.tryParse(rateCtrl.text) ?? 0.0;
                        if (rate < 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Rate cannot be negative.')),
                          );
                          return;
                        }
                        bloc.add(
                          AddItemEvent(
                            name: nameCtrl.text.trim(),
                            hsnSac: hsnCtrl.text.trim(),
                            rate: rate,
                            unit: unit,
                            taxRate: taxRate,
                            itemType: itemType,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
