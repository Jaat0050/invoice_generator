import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppData/userData/repo/get_user_data.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppFunctions/utils/gst_calculator.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../../../AppWidgets/signature_pad_dialog.dart';
import '../../Customers/data/model/customer_model.dart';
import '../../Customers/data/repo/customer_repository.dart';
import '../../Customers/view/customer_form_screen.dart';
import '../../Items/data/model/item_model.dart';
import '../../Items/data/repo/item_repository.dart';
import '../../Settings/data/repo/settings_repository.dart';
import '../bloc/create_invoice/create_invoice_bloc.dart';
import '../bloc/create_invoice/create_invoice_event.dart';
import '../bloc/create_invoice/create_invoice_state.dart';
import '../data/model/invoice_item_model.dart';
import '../data/model/invoice_model.dart';
import '../data/repo/invoice_repository.dart';
import 'invoice_preview_screen.dart';

class CreateInvoiceWizardScreen extends StatelessWidget {
  final InvoiceRepository? invoiceRepository;
  final CustomerRepository? customerRepository;
  final ItemRepository? itemRepository;
  final SettingsRepository? settingsRepository;
  final GetUserData? userDataRepo;

  const CreateInvoiceWizardScreen({
    super.key,
    this.invoiceRepository,
    this.customerRepository,
    this.itemRepository,
    this.settingsRepository,
    this.userDataRepo,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateInvoiceBloc(
        invoiceRepository: invoiceRepository ?? InvoiceRepository(),
        customerRepository: customerRepository,
        itemRepository: itemRepository,
        settingsRepository: settingsRepository,
        userDataRepo: userDataRepo,
      )..add(const InitializeCreateInvoiceEvent()),
      child: _CreateInvoiceWizardView(
        invoiceRepository: invoiceRepository,
        customerRepository: customerRepository,
      ),
    );
  }
}

class _CreateInvoiceWizardView extends StatefulWidget {
  final InvoiceRepository? invoiceRepository;
  final CustomerRepository? customerRepository;

  const _CreateInvoiceWizardView({
    this.invoiceRepository,
    this.customerRepository,
  });

  @override
  State<_CreateInvoiceWizardView> createState() => _CreateInvoiceWizardViewState();
}

class _CreateInvoiceWizardViewState extends State<_CreateInvoiceWizardView> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _initializedDefaults = false;

  // Step 1: Invoice Details
  bool _isGstInvoice = true;
  late TextEditingController _invoiceTitleController;
  late TextEditingController _invoiceNumController;
  late TextEditingController _poNumController;
  DateTime _invoiceDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 15));
  String _selectedPaymentTerms = 'Net 15 Days';
  String _placeOfSupply = 'Maharashtra';

  // Step 2: Customer
  CustomerModel? _selectedCustomer;

  // Step 3: Items
  final List<InvoiceItemModel> _selectedItems = [];

  // Step 4: Notes & Terms
  late TextEditingController _notesController;
  late TextEditingController _termsController;

  static const Map<String, String> _indianStates = {
    'None / Not Applicable': '',
    'Maharashtra': '27',
    'Karnataka': '29',
    'Delhi': '07',
    'Tamil Nadu': '33',
    'Gujarat': '24',
    'Telangana': '36',
    'Uttar Pradesh': '09',
    'West Bengal': '19',
    'Rajasthan': '08',
    'Haryana': '06',
    'Kerala': '32',
    'Madhya Pradesh': '23',
    'Punjab': '03',
    'Andhra Pradesh': '37',
    'Bihar': '10',
    'Odisha': '21',
    'Assam': '18',
    'Jharkhand': '20',
    'Chhattisgarh': '22',
    'Uttarakhand': '05',
    'Himachal Pradesh': '02',
    'Goa': '30',
    'Chandigarh': '04',
    'Puducherry': '34',
  };

  @override
  void initState() {
    super.initState();
    _invoiceTitleController = TextEditingController(text: 'TAX INVOICE');
    _invoiceNumController = TextEditingController(text: 'INV-1001');
    _poNumController = TextEditingController();
    _notesController = TextEditingController(text: 'Thank you for your business!');
    _termsController = TextEditingController(
      text: '1. Payment due within 15 days.\n2. Goods once sold will not be taken back.',
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _invoiceTitleController.dispose();
    _invoiceNumController.dispose();
    _poNumController.dispose();
    _notesController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  void _applyInitialState(CreateInvoiceState state) {
    if (_initializedDefaults) return;
    final business = state.business;
    if (business == null) return;

    _initializedDefaults = true;
    _invoiceNumController.text = '${business.invoicePrefix}${business.nextInvoiceNumber}';
    _placeOfSupply = _indianStates.containsKey(business.state) ? business.state : 'Maharashtra';

    final settings = state.appSettings;
    _dueDate = _invoiceDate.add(Duration(days: settings.defaultDueDays));
    _selectedPaymentTerms = 'Net ${settings.defaultDueDays} Days';
    if (settings.defaultNotes.isNotEmpty) {
      _notesController.text = settings.defaultNotes;
    }
    if (settings.defaultTerms.isNotEmpty) {
      _termsController.text = settings.defaultTerms;
    }
  }

  GstSupplyType _getSupplyType(BusinessModel business) {
    if (!_isGstInvoice || _placeOfSupply == 'None / Not Applicable') {
      return GstSupplyType.intraState;
    }
    if (_placeOfSupply.toLowerCase() == business.state.toLowerCase()) {
      return GstSupplyType.intraState;
    }
    return GstSupplyType.interState;
  }

  void _recalculateAllItemsForGstMode(BusinessModel business) {
    final supplyType = _getSupplyType(business);
    for (int i = 0; i < _selectedItems.length; i++) {
      final item = _selectedItems[i];
      final calc = GstCalculator.calculateLineItem(
        quantity: item.quantity,
        rate: item.rate,
        discountPercent: item.discountPercent,
        taxRate: item.taxRate,
        supplyType: supplyType,
        isGst: _isGstInvoice,
      );
      _selectedItems[i] = item.copyWith(
        discountAmount: calc.discountAmount,
        taxableAmount: calc.taxableAmount,
        cgstAmount: calc.cgstAmount,
        sgstAmount: calc.sgstAmount,
        igstAmount: calc.igstAmount,
        totalAmount: calc.totalAmount,
      );
    }
  }

  InvoiceTotalsCalculation _calculateTotals(CreateInvoiceState state) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final supplyType = _getSupplyType(business);
    final calcs = _selectedItems.map((item) {
      return GstCalculator.calculateLineItem(
        quantity: item.quantity,
        rate: item.rate,
        discountPercent: item.discountPercent,
        taxRate: item.taxRate,
        supplyType: supplyType,
        isGst: _isGstInvoice,
      );
    }).toList();

    return GstCalculator.calculateInvoiceTotals(
      items: calcs,
      enableRoundOff: state.appSettings.autoRoundOff,
    );
  }

  void _nextStep() {
    if (_currentStep == 1 && _selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer before proceeding'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (_currentStep == 2 && _selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item to your invoice'), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_currentStep < 3) {
      setState(() => _currentStep++);
      _pageController.animateToPage(_currentStep, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(_currentStep, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      appNavigationMethods.goBack(context);
    }
  }

  Future<void> _onGeneratePressed(CreateInvoiceState state) async {
    final business = state.business;
    if (_selectedCustomer == null || _selectedItems.isEmpty || business == null) return;

    // 1. Check mandatory signature before generating invoice
    if (business.signatureUrl == null || business.signatureUrl!.isEmpty) {
      final newSigUrl = await _promptSignatureUpload();
      if (!mounted) return;
      if (newSigUrl == null || newSigUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authorized signature is required to generate an invoice.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      context.read<CreateInvoiceBloc>().add(UpdateBusinessSignatureEvent(newSigUrl));
    }

    // 2. Recalculate & construct InvoiceModel
    _recalculateAllItemsForGstMode(business);
    final totals = _calculateTotals(state);
    final supplyType = _getSupplyType(business);
    final customTitle = _invoiceTitleController.text.trim().isEmpty
        ? (_isGstInvoice ? 'TAX INVOICE' : 'BILL OF SUPPLY')
        : _invoiceTitleController.text.trim();

    final invoice = InvoiceModel(
      id: DateTime.now().millisecondsSinceEpoch,
      businessId: business.id,
      invoiceNumber: _invoiceNumController.text.trim(),
      poNumber: _poNumController.text.trim().isEmpty ? null : _poNumController.text.trim(),
      invoiceTitle: customTitle,
      isGst: _isGstInvoice,
      invoiceDate: _invoiceDate,
      dueDate: _dueDate,
      customer: _selectedCustomer!,
      items: List.from(_selectedItems),
      gstType: supplyType == GstSupplyType.intraState ? GstType.intraState : GstType.interState,
      placeOfSupply: _placeOfSupply == 'None / Not Applicable' ? null : _placeOfSupply,
      placeOfSupplyStateCode: _indianStates[_placeOfSupply],
      subtotal: totals.subtotal,
      totalDiscount: totals.totalDiscount,
      taxableAmount: totals.taxableAmount,
      totalCgst: totals.totalCgst,
      totalSgst: totals.totalSgst,
      totalIgst: totals.totalIgst,
      roundOff: totals.roundOff,
      grandTotal: totals.grandTotal,
      totalPaid: 0.0,
      balanceDue: totals.grandTotal,
      status: InvoiceStatus.unpaid,
      notes: _notesController.text.trim(),
      termsAndConditions: _termsController.text.trim(),
      templateId: state.templateConfig.templateId,
      createdAt: DateTime.now(),
    );

    if (mounted) {
      context.read<CreateInvoiceBloc>().add(GenerateInvoiceEvent(invoice));
    }
  }

  Future<String?> _promptSignatureUpload() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Authorized Signature Required'),
        content: const Text(
          'To generate legally compliant invoices, please add or draw your business authorized signature once. It will be saved to your business profile for future invoices.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add Signature'),
          ),
        ],
      ),
    );

    if (proceed != true || !mounted) return null;
    return SignaturePadDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = ['1. Invoice Info', '2. Select Client', '3. Add Items', '4. Review & Save'];

    return BlocConsumer<CreateInvoiceBloc, CreateInvoiceState>(
      listenWhen: (prev, curr) => curr.status != prev.status || curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.status == CreateInvoiceStatus.ready && !_initializedDefaults) {
          setState(() => _applyInitialState(state));
        }

        if (state.status == CreateInvoiceStatus.created && state.createdInvoice != null) {
          final created = state.createdInvoice!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invoice ${created.invoiceNumber} created!')),
          );
          appNavigationMethods.pushReplacementNavigation(
            context,
            InvoicePreviewScreen(
              invoiceId: created.id,
              repository: widget.invoiceRepository,
            ),
          );
        } else if (state.status == CreateInvoiceStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<CreateInvoiceBloc>().add(const ClearCreateInvoiceFeedbackEvent());
        }
      },
      builder: (context, state) {
        if (state.status == CreateInvoiceStatus.ready && !_initializedDefaults && state.business != null) {
          _applyInitialState(state);
        }

        if (state.isLoading && state.business == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Create Invoice'),
            body: const ListShimmerBuilderWidget(itemCount: 4),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            leading: IconButton(
              tooltip: _currentStep == 0 ? 'Close Wizard' : 'Previous Step',
              icon: const Icon(Icons.arrow_back),
              onPressed: _prevStep,
            ),
            title: Text(stepTitles[_currentStep], style: AppTypography.headingMedium),
            actions: [
              TextButton(
                onPressed: () => appNavigationMethods.goBack(context),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(6),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 4,
                backgroundColor: AppColors.surfaceVariant,
                color: AppColors.primary,
              ),
            ),
          ),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1Details(state),
                _buildStep2Customer(state),
                _buildStep3Items(state),
                _buildStep4Review(state),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      flex: 1,
                      child: AppButton(
                        label: 'Back',
                        variant: ButtonVariant.outline,
                        onPressed: _prevStep,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: _currentStep < 3
                        ? AppButton(
                            label: 'Next Step',
                            onPressed: _nextStep,
                          )
                        : AppButton(
                            label: 'Generate Invoice',
                            isLoading: state.isButtonLoading,
                            onPressed: () => _onGeneratePressed(state),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== STEP 1: DETAILS ====================
  Widget _buildStep1Details(CreateInvoiceState state) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final presets = _isGstInvoice
        ? ['TAX INVOICE', 'PROFORMA INVOICE', 'RETAIL INVOICE']
        : ['BILL OF SUPPLY', 'INVOICE', 'ESTIMATE', 'RECEIPT', 'QUOTATION'];

    return ListView(
      padding: AppDimensions.pagePadding,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(
              color: _isGstInvoice ? AppColors.primary.withValues(alpha: 0.4) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isGstInvoice ? AppColors.primaryContainer : AppColors.surfaceVariant,
                  borderRadius: AppDimensions.roundedSm,
                ),
                child: Icon(
                  _isGstInvoice ? Icons.account_balance_outlined : Icons.receipt_outlined,
                  color: _isGstInvoice ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GST Compliant Invoice', style: AppTypography.labelLarge),
                    Text(
                      _isGstInvoice
                          ? 'Includes GSTIN, HSN & CGST/SGST/IGST breakdown'
                          : 'Non-GST Bill of Supply / Estimate (0% Tax)',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isGstInvoice,
                onChanged: (val) {
                  setState(() {
                    _isGstInvoice = val;
                    if (val) {
                      if (_invoiceTitleController.text.trim() == 'BILL OF SUPPLY' ||
                          _invoiceTitleController.text.trim().isEmpty) {
                        _invoiceTitleController.text = 'TAX INVOICE';
                      }
                    } else {
                      if (_invoiceTitleController.text.trim() == 'TAX INVOICE' ||
                          _invoiceTitleController.text.trim().isEmpty) {
                        _invoiceTitleController.text = 'BILL OF SUPPLY';
                      }
                    }
                    _recalculateAllItemsForGstMode(business);
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Document Title (Editable)',
          hint: 'e.g. TAX INVOICE, PROFORMA INVOICE, ESTIMATE',
          controller: _invoiceTitleController,
          prefixIcon: const Icon(Icons.title_outlined, size: 20),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: presets.map((title) {
            final isSelected = _invoiceTitleController.text.trim().toUpperCase() == title;
            return ChoiceChip(
              label: Text(title, style: AppTypography.labelSmall),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _invoiceTitleController.text = title);
              },
              selectedColor: AppColors.primaryContainer,
              visualDensity: VisualDensity.compact,
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Invoice Number *',
                controller: _invoiceNumController,
                prefixIcon: const Icon(Icons.tag, size: 18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'PO / Ref Number',
                hint: 'Optional',
                controller: _poNumController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _DatePickerTile(
                label: 'Invoice Date',
                date: _invoiceDate,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _invoiceDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _invoiceDate = picked);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DatePickerTile(
                label: 'Due Date',
                date: _dueDate,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Payment Terms', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedPaymentTerms,
              items: ['Due on Receipt', 'Net 7 Days', 'Net 15 Days', 'Net 30 Days', 'Net 45 Days']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e, style: AppTypography.bodyMedium)))
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedPaymentTerms = val;
                  if (val == 'Due on Receipt') _dueDate = _invoiceDate;
                  if (val == 'Net 7 Days') _dueDate = _invoiceDate.add(const Duration(days: 7));
                  if (val == 'Net 15 Days') _dueDate = _invoiceDate.add(const Duration(days: 15));
                  if (val == 'Net 30 Days') _dueDate = _invoiceDate.add(const Duration(days: 30));
                  if (val == 'Net 45 Days') _dueDate = _invoiceDate.add(const Duration(days: 45));
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Place of Supply (Optional / For GST Split)',
          style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _indianStates.containsKey(_placeOfSupply) ? _placeOfSupply : 'Maharashtra',
              items: _indianStates.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value.isEmpty ? e.key : '${e.key} (${e.value})'),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _placeOfSupply = val;
                    _recalculateAllItemsForGstMode(business);
                  });
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_isGstInvoice)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: AppDimensions.roundedSm,
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _placeOfSupply == 'None / Not Applicable'
                        ? 'Default Supply: Intra-State CGST + SGST applied'
                        : _getSupplyType(business) == GstSupplyType.intraState
                            ? 'Intra-State Supply (${business.state} → $_placeOfSupply): CGST + SGST applied'
                            : 'Inter-State Supply (${business.state} → $_placeOfSupply): IGST applied',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ==================== STEP 2: CUSTOMER ====================
  Widget _buildStep2Customer(CreateInvoiceState state) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final customers = state.customers;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Select Customer', style: AppTypography.headingSmall),
              TextButton.icon(
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('+ Quick Add Client'),
                onPressed: () async {
                  final bloc = context.read<CreateInvoiceBloc>();
                  final newCustomer = await CustomerFormBottomSheet.show(
                    context,
                    repository: widget.customerRepository,
                  );
                  if (newCustomer != null && mounted) {
                    bloc.add(const RefreshCustomersAndItemsEvent());
                    setState(() {
                      _selectedCustomer = newCustomer;
                      _placeOfSupply = newCustomer.billingState;
                      _recalculateAllItemsForGstMode(business);
                    });
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: customers.isEmpty
              ? const Center(child: Text('No customers found. Tap + Quick Add Client above!'))
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: customers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final customer = customers[index];
                    final isSelected = _selectedCustomer?.id == customer.id;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCustomer = customer;
                          _placeOfSupply = customer.billingState;
                          _recalculateAllItemsForGstMode(business);
                        });
                      },
                      borderRadius: AppDimensions.roundedMd,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryContainer : AppColors.surface,
                          borderRadius: AppDimensions.roundedMd,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                              child: Icon(
                                isSelected ? Icons.check : Icons.business,
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customer.companyName ?? customer.name,
                                    style: AppTypography.headingSmall.copyWith(fontSize: 15),
                                  ),
                                  Text(
                                    '${customer.name} • ${customer.billingState}',
                                    style: AppTypography.bodySmall,
                                  ),
                                  if (customer.gstin != null && customer.gstin!.isNotEmpty)
                                    Text('GSTIN: ${customer.gstin}', style: AppTypography.labelSmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== STEP 3: LINE ITEMS ====================
  Widget _buildStep3Items(CreateInvoiceState state) {
    final totals = _calculateTotals(state);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: '+ Catalog Item',
                  icon: Icons.inventory_2_outlined,
                  variant: ButtonVariant.outline,
                  onPressed: () => _showCatalogPicker(state),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: '+ Custom Item',
                  icon: Icons.add,
                  onPressed: () => _showCustomItemForm(state),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _selectedItems.isEmpty
              ? const Center(
                  child: Text('No items added yet.\nPick from catalog or add a custom item.', textAlign: TextAlign.center),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _selectedItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _selectedItems[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.roundedMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(item.description, style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                              ),
                              IconButton(
                                tooltip: 'Remove Item',
                                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                onPressed: () => setState(() => _selectedItems.removeAt(index)),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: 'Decrease Quantity',
                                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                                    onPressed: () {
                                      if (item.quantity > 1) {
                                        _updateItemQty(state, index, item.quantity - 1);
                                      }
                                    },
                                  ),
                                  Text('${item.quantity} ${item.unit}', style: AppTypography.labelLarge),
                                  IconButton(
                                    tooltip: 'Increase Quantity',
                                    icon: const Icon(Icons.add_circle_outline, size: 20),
                                    onPressed: () => _updateItemQty(state, index, item.quantity + 1),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${CurrencyFormatter.format(item.rate)}/unit${_isGstInvoice ? ' + ${item.taxRate.toStringAsFixed(0)}% GST' : ''}',
                                    style: AppTypography.bodySmall,
                                  ),
                                  Text(CurrencyFormatter.format(item.totalAmount), style: AppTypography.currencySmall),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        if (_selectedItems.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primaryContainer,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Live Grand Total:', style: AppTypography.headingSmall),
                Text(
                  CurrencyFormatter.format(totals.grandTotal),
                  style: AppTypography.currencyMedium.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _updateItemQty(CreateInvoiceState state, int index, double newQty) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final item = _selectedItems[index];
    final calc = GstCalculator.calculateLineItem(
      quantity: newQty,
      rate: item.rate,
      discountPercent: item.discountPercent,
      taxRate: item.taxRate,
      supplyType: _getSupplyType(business),
      isGst: _isGstInvoice,
    );
    setState(() {
      _selectedItems[index] = item.copyWith(
        quantity: newQty,
        discountAmount: calc.discountAmount,
        taxableAmount: calc.taxableAmount,
        cgstAmount: calc.cgstAmount,
        sgstAmount: calc.sgstAmount,
        igstAmount: calc.igstAmount,
        totalAmount: calc.totalAmount,
      );
    });
  }

  void _showCatalogPicker(CreateInvoiceState state) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final catalogItems = state.items;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pick from Catalog', style: AppTypography.headingMedium),
            const SizedBox(height: 12),
            Expanded(
              child: catalogItems.isEmpty
                  ? const Center(child: Text('No items in catalog yet.'))
                  : ListView.builder(
                      itemCount: catalogItems.length,
                      itemBuilder: (c, i) {
                        final item = catalogItems[i];
                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text(
                            '${CurrencyFormatter.format(item.rate)} / ${item.unit} • GST ${item.taxRate.toStringAsFixed(0)}%',
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            _addItemModel(business, item, 1);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _addItemModel(BusinessModel business, ItemModel item, double qty) {
    final calc = GstCalculator.calculateLineItem(
      quantity: qty,
      rate: item.rate,
      taxRate: item.taxRate,
      supplyType: _getSupplyType(business),
      isGst: _isGstInvoice,
    );
    setState(() {
      _selectedItems.add(
        InvoiceItemModel(
          itemId: item.id,
          description: item.name,
          hsnSac: item.hsnSac,
          quantity: qty,
          unit: item.unit,
          rate: item.rate,
          taxableAmount: calc.taxableAmount,
          taxRate: item.taxRate,
          cgstAmount: calc.cgstAmount,
          sgstAmount: calc.sgstAmount,
          igstAmount: calc.igstAmount,
          totalAmount: calc.totalAmount,
        ),
      );
    });
  }

  void _showCustomItemForm(CreateInvoiceState state) {
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final descCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    double taxRate = 18.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Add Custom Line Item', style: AppTypography.headingMedium),
              const SizedBox(height: 12),
              AppTextField(label: 'Item Description *', controller: descCtrl),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(label: 'Qty', controller: qtyCtrl, keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(label: 'Rate (₹)', controller: rateCtrl, keyboardType: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_isGstInvoice)
                DropdownButtonFormField<double>(
                  value: taxRate,
                  decoration: const InputDecoration(labelText: 'GST %'),
                  items: [0.0, 5.0, 12.0, 18.0, 28.0].map((e) => DropdownMenuItem(value: e, child: Text('$e%'))).toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => taxRate = v);
                  },
                ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Add to Invoice',
                onPressed: () {
                  final qty = double.tryParse(qtyCtrl.text) ?? 1.0;
                  final rate = double.tryParse(rateCtrl.text) ?? 0.0;
                  if (descCtrl.text.trim().isEmpty || rate <= 0) return;

                  final calc = GstCalculator.calculateLineItem(
                    quantity: qty,
                    rate: rate,
                    taxRate: taxRate,
                    supplyType: _getSupplyType(business),
                    isGst: _isGstInvoice,
                  );
                  setState(() {
                    _selectedItems.add(
                      InvoiceItemModel(
                        description: descCtrl.text.trim(),
                        quantity: qty,
                        rate: rate,
                        taxableAmount: calc.taxableAmount,
                        taxRate: taxRate,
                        cgstAmount: calc.cgstAmount,
                        sgstAmount: calc.sgstAmount,
                        igstAmount: calc.igstAmount,
                        totalAmount: calc.totalAmount,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== STEP 4: REVIEW & SAVE ====================
  Widget _buildStep4Review(CreateInvoiceState state) {
    final totals = _calculateTotals(state);
    final business = state.business ?? const BusinessModel(id: 1, name: 'My Business');
    final supplyType = _getSupplyType(business);

    return ListView(
      padding: AppDimensions.pagePadding,
      children: [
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _invoiceTitleController.text.trim().isEmpty
                        ? (_isGstInvoice ? 'TAX INVOICE' : 'BILL OF SUPPLY')
                        : _invoiceTitleController.text.trim(),
                    style: AppTypography.labelSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                  Text('No: ${_invoiceNumController.text}', style: AppTypography.labelLarge),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Billed To: ${_selectedCustomer?.companyName ?? _selectedCustomer?.name ?? ''}',
                style: AppTypography.headingSmall,
              ),
              const Divider(height: 20),
              _TotalRow('Subtotal', totals.subtotal),
              if (totals.totalDiscount > 0) _TotalRow('Discount', -totals.totalDiscount),
              if (_isGstInvoice) ...[
                _TotalRow('Taxable Amount', totals.taxableAmount),
                if (supplyType == GstSupplyType.intraState) ...[
                  _TotalRow('CGST', totals.totalCgst),
                  _TotalRow('SGST', totals.totalSgst),
                ] else
                  _TotalRow('IGST', totals.totalIgst),
              ],
              _TotalRow('Round Off', totals.roundOff),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Grand Total', style: AppTypography.headingMedium),
                  Text(
                    CurrencyFormatter.format(totals.grandTotal),
                    style: AppTypography.currencyLarge.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Customer Notes', controller: _notesController, maxLines: 2),
        const SizedBox(height: 16),
        AppTextField(label: 'Terms & Conditions', controller: _termsController, maxLines: 3),
      ],
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerTile({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppDimensions.roundedMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelSmall),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormatter.format(date), style: AppTypography.labelLarge),
                const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double amount;

  const _TotalRow(this.label, this.amount);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium),
          Text(CurrencyFormatter.format(amount), style: AppTypography.currencySmall),
        ],
      ),
    );
  }
}
