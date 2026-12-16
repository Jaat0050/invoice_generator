import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/validators.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/app_text_field.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/image_upload_card.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/list_shimmer_builder_widget.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../data/repo/settings_repository.dart';

class BusinessProfileScreen extends StatelessWidget {
  final SettingsRepository? repository;

  const BusinessProfileScreen({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsBloc(repository: repository ?? SettingsRepository())
        ..add(const InitializeSettingsEvent()),
      child: const _BusinessProfileView(),
    );
  }
}

class _BusinessProfileView extends StatefulWidget {
  const _BusinessProfileView();

  @override
  State<_BusinessProfileView> createState() => _BusinessProfileViewState();
}

class _BusinessProfileViewState extends State<_BusinessProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _legalCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _prefixCtrl = TextEditingController();
  final _nextNumCtrl = TextEditingController();

  String _selectedState = 'Maharashtra';
  String _selectedStateCode = '27';
  String? _logoUrl;
  String? _signatureUrl;
  bool _initialized = false;
  BusinessModel? _baseBusiness;

  static const Map<String, String> _indianStates = {
    'Andaman and Nicobar Islands': '35',
    'Andhra Pradesh': '37',
    'Arunachal Pradesh': '12',
    'Assam': '18',
    'Bihar': '10',
    'Chandigarh': '04',
    'Chhattisgarh': '22',
    'Dadra and Nagar Haveli and Daman and Diu': '26',
    'Delhi': '07',
    'Goa': '30',
    'Gujarat': '24',
    'Haryana': '06',
    'Himachal Pradesh': '02',
    'Jammu and Kashmir': '01',
    'Jharkhand': '20',
    'Karnataka': '29',
    'Kerala': '32',
    'Ladakh': '38',
    'Lakshadweep': '31',
    'Madhya Pradesh': '23',
    'Maharashtra': '27',
    'Manipur': '14',
    'Meghalaya': '17',
    'Mizoram': '15',
    'Nagaland': '13',
    'Odisha': '21',
    'Puducherry': '34',
    'Punjab': '03',
    'Rajasthan': '08',
    'Sikkim': '11',
    'Tamil Nadu': '33',
    'Telangana': '36',
    'Tripura': '16',
    'Uttar Pradesh': '09',
    'Uttarakhand': '05',
    'West Bengal': '19',
    'Other Territory': '97',
  };

  @override
  void dispose() {
    _nameCtrl.dispose();
    _legalCtrl.dispose();
    _gstinCtrl.dispose();
    _panCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _prefixCtrl.dispose();
    _nextNumCtrl.dispose();
    super.dispose();
  }

  void _populate(BusinessModel biz) {
    if (_initialized) return;
    _initialized = true;
    _baseBusiness = biz;
    _nameCtrl.text = biz.name;
    _legalCtrl.text = biz.legalName ?? '';
    _gstinCtrl.text = biz.gstin ?? '';
    _panCtrl.text = biz.pan ?? '';
    _phoneCtrl.text = biz.phone ?? '';
    _emailCtrl.text = biz.email ?? '';
    _addressCtrl.text = biz.address ?? '';
    _cityCtrl.text = biz.city ?? '';
    _pincodeCtrl.text = biz.pincode ?? '';
    _prefixCtrl.text = biz.invoicePrefix;
    _nextNumCtrl.text = biz.nextInvoiceNumber.toString();
    _selectedState = _indianStates.containsKey(biz.state) ? biz.state : 'Maharashtra';
    _selectedStateCode = _indianStates[_selectedState] ?? biz.stateCode ?? '27';
    _logoUrl = biz.logoUrl;
    _signatureUrl = biz.signatureUrl;
  }

  void _onGstinChanged(String value) {
    final clean = value.trim().toUpperCase();
    if (clean.length >= 2) {
      final code = clean.substring(0, 2);
      final match = _indianStates.entries.where((e) => e.value == code).firstOrNull;
      if (match != null) {
        setState(() {
          _selectedState = match.key;
          _selectedStateCode = match.value;
        });
      }
    }
    if (clean.length >= 12 && _panCtrl.text.trim().isEmpty) {
      _panCtrl.text = clean.substring(2, 12);
    }
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final current = _baseBusiness ?? const BusinessModel(id: 1, name: 'My Business');

    final updated = current.copyWith(
      name: _nameCtrl.text.trim(),
      legalName: _legalCtrl.text.trim().isEmpty ? null : _legalCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim().isEmpty ? null : _gstinCtrl.text.trim().toUpperCase(),
      pan: _panCtrl.text.trim().isEmpty ? null : _panCtrl.text.trim().toUpperCase(),
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim().isEmpty ? null : _pincodeCtrl.text.trim(),
      state: _selectedState,
      stateCode: _selectedStateCode,
      invoicePrefix: _prefixCtrl.text.trim().isEmpty ? 'INV-' : _prefixCtrl.text.trim(),
      nextInvoiceNumber: int.tryParse(_nextNumCtrl.text.trim()) ?? current.nextInvoiceNumber,
      logoUrl: _logoUrl,
      signatureUrl: _signatureUrl,
    );

    context.read<SettingsBloc>().add(SaveBusinessProfileEvent(updated));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (prev, curr) => curr.status != prev.status || curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.business != null && !_initialized) {
          setState(() => _populate(state.business!));
        }
        if (state.status == SettingsStatus.saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.successMessage ?? 'Business profile saved!')),
          );
          appNavigationMethods.goBack(context);
        } else if (state.status == SettingsStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!), backgroundColor: AppColors.error),
          );
          context.read<SettingsBloc>().add(const ClearSettingsFeedbackEvent());
        }
      },
      builder: (context, state) {
        if (state.business != null && !_initialized) {
          _populate(state.business!);
        }

        if (state.isLoading && state.business == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Business Profile'),
            body: const ListShimmerBuilderWidget(itemCount: 4),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(context: context, title: 'Business Profile'),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: AppDimensions.pagePadding,
                children: [
                  ImageUploadCard(
                    title: 'Business Logo',
                    subtitle: 'Shown cleanly at the top-left of your PDF invoices (max 200KB).',
                    currentUrl: _logoUrl,
                    onImageUpdated: (newUrl) => setState(() => _logoUrl = newUrl),
                  ),
                  const SizedBox(height: 16),
                  ImageUploadCard(
                    title: 'Authorized Signature',
                    subtitle: 'Draw digitally or pick an image to sign your invoices (max 200KB).',
                    currentUrl: _signatureUrl,
                    isSignature: true,
                    onImageUpdated: (newUrl) => setState(() => _signatureUrl = newUrl),
                  ),
                  const SizedBox(height: 24),
                  Text('Business Identity', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'Business Name *',
                    controller: _nameCtrl,
                    validator: (v) => Validators.required(v, 'Business name is required'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: 'Legal / Registered Name', controller: _legalCtrl),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'GSTIN (Optional)',
                          controller: _gstinCtrl,
                          validator: Validators.gstin,
                          onChanged: _onGstinChanged,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'PAN',
                          controller: _panCtrl,
                          validator: Validators.pan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Contact & Registered Address', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Phone',
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          validator: Validators.phone,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Email',
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: 'Street Address', controller: _addressCtrl, maxLines: 2),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'City', controller: _cityCtrl)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Pincode',
                          controller: _pincodeCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'State & Place of Origin',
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
                        items: _indianStates.entries
                            .map((e) => DropdownMenuItem(value: e.key, child: Text('${e.key} (${e.value})')))
                            .toList(),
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
                  const SizedBox(height: 20),
                  Text('Invoice Numbering', style: AppTypography.headingSmall),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: AppTextField(label: 'Invoice Prefix', controller: _prefixCtrl)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Next Invoice #',
                          controller: _nextNumCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: 'Save Business Profile',
                    isLoading: state.isButtonLoading,
                    onPressed: _onSave,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
