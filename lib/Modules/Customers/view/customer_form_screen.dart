import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/local/constants.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/validators.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../bloc/customer_form/customer_form_bloc.dart';
import '../bloc/customer_form/customer_form_event.dart';
import '../bloc/customer_form/customer_form_state.dart';
import '../data/model/customer_model.dart';
import '../data/repo/customer_repository.dart';

class CustomerFormScreen extends StatelessWidget {
  final CustomerModel? customerToEdit;
  final CustomerRepository? repository;

  const CustomerFormScreen({super.key, this.customerToEdit, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerFormBloc(repository: repository ?? CustomerRepository()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBarBuilder(
          context: context,
          title: customerToEdit != null ? 'Edit Customer' : 'Add Customer',
        ),
        body: _CustomerFormBody(customerToEdit: customerToEdit),
      ),
    );
  }
}

class CustomerFormBottomSheet extends StatelessWidget {
  final CustomerModel? initialCustomer;
  final CustomerRepository? repository;

  const CustomerFormBottomSheet({super.key, this.initialCustomer, this.repository});

  static Future<CustomerModel?> show(
    BuildContext context, {
    CustomerModel? initialCustomer,
    CustomerRepository? repository,
  }) {
    return showModalBottomSheet<CustomerModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomerFormBottomSheet(
        initialCustomer: initialCustomer,
        repository: repository,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerFormBloc(repository: repository ?? CustomerRepository()),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      initialCustomer != null ? 'Edit Customer' : 'Quick Add Customer',
                      style: AppTypography.headingMedium,
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                      onPressed: () => appNavigationMethods.goBack(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _CustomerFormBody(
                  customerToEdit: initialCustomer,
                  scrollController: scrollController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerFormBody extends StatefulWidget {
  final CustomerModel? customerToEdit;
  final ScrollController? scrollController;

  const _CustomerFormBody({this.customerToEdit, this.scrollController});

  @override
  State<_CustomerFormBody> createState() => _CustomerFormBodyState();
}

class _CustomerFormBodyState extends State<_CustomerFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _gstinController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;

  late String _selectedState;
  late String _selectedStateCode;

  static const Map<String, String> _indianStates = {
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
    'Jammu and Kashmir': '01',
    'Puducherry': '34',
  };

  @override
  void initState() {
    super.initState();
    final c = widget.customerToEdit;
    _nameController = TextEditingController(text: c?.name ?? '');
    _companyController = TextEditingController(text: c?.companyName ?? '');
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _emailController = TextEditingController(text: c?.email ?? '');
    _gstinController = TextEditingController(text: c?.gstin ?? '');
    _addressController = TextEditingController(text: c?.billingAddress ?? '');
    _cityController = TextEditingController(text: c?.billingCity ?? '');
    _pincodeController = TextEditingController(text: c?.billingPincode ?? '');
    _selectedState = c?.billingState ?? 'Maharashtra';
    _selectedStateCode = c?.billingStateCode ?? (_indianStates[_selectedState] ?? '27');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _gstinController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isEdit = widget.customerToEdit != null;
    final gstinText = _gstinController.text.trim().toUpperCase();
    final customer = CustomerModel(
      id: widget.customerToEdit?.id ?? DateTime.now().millisecondsSinceEpoch,
      businessId: widget.customerToEdit?.businessId ?? constant.activeBusinessId,
      name: _nameController.text.trim(),
      companyName: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      gstin: gstinText.isEmpty ? null : gstinText,
      billingAddress: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      billingCity: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      billingState: _selectedState,
      billingStateCode: _selectedStateCode,
      billingPincode: _pincodeController.text.trim().isEmpty ? null : _pincodeController.text.trim(),
      createdAt: widget.customerToEdit?.createdAt ?? DateTime.now(),
      totalSales: widget.customerToEdit?.totalSales ?? 0.0,
      totalPaid: widget.customerToEdit?.totalPaid ?? 0.0,
      outstandingAmount: widget.customerToEdit?.outstandingAmount ?? 0.0,
    );

    context.read<CustomerFormBloc>().add(SaveCustomerEvent(customer: customer, isEdit: isEdit));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.customerToEdit != null;

    return BlocConsumer<CustomerFormBloc, CustomerFormState>(
      listenWhen: (prev, curr) => curr.status != prev.status,
      listener: (context, state) {
        if (state.status == CustomerFormStatus.success && state.savedCustomer != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isEdit ? 'Customer updated!' : 'Customer added successfully!')),
          );
          appNavigationMethods.goBackWithResult<CustomerModel>(context, state.savedCustomer);
        } else if (state.status == CustomerFormStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<CustomerFormBloc>().add(const ClearCustomerFormFeedbackEvent());
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          controller: widget.scrollController,
          padding: AppDimensions.pagePadding.copyWith(bottom: MediaQuery.viewInsetsOf(context).bottom + 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Contact Name *',
                  hint: 'e.g. Rajesh Verma',
                  controller: _nameController,
                  validator: (v) => Validators.required(v, 'Contact name is required'),
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Company / Business Name',
                  hint: 'e.g. Apex Innovations Pvt Ltd',
                  controller: _companyController,
                  prefixIcon: const Icon(Icons.business_outlined, size: 20),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Phone Number *',
                        hint: '+91 98201 12345',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (v) => Validators.required(v, 'Phone is required') ?? Validators.phone(v),
                        prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Email Address',
                        hint: 'billing@company.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Tax & Billing Address', style: AppTypography.headingSmall),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'GSTIN (Optional)',
                  hint: '27AABCA1234D1Z5',
                  controller: _gstinController,
                  validator: Validators.gstin,
                  prefixIcon: const Icon(Icons.receipt_outlined, size: 20),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Street / Building Address',
                  hint: '402, Tech Park, Andheri East',
                  controller: _addressController,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'City',
                        hint: 'Mumbai',
                        controller: _cityController,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Pincode',
                        hint: '400069',
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Billing State (Place of Supply)',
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
                      value: _indianStates.containsKey(_selectedState) ? _selectedState : 'Maharashtra',
                      items: _indianStates.entries.map((e) {
                        return DropdownMenuItem(
                          value: e.key,
                          child: Text('${e.key} (${e.value})', style: AppTypography.bodyMedium),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedState = val;
                            _selectedStateCode = _indianStates[val] ?? '27';
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: isEdit ? 'Update Customer' : 'Save Customer',
                  isLoading: state.isButtonLoading,
                  onPressed: _onSave,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
