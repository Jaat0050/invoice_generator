import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppFunctions/app_colors.dart';
import '../../../AppFunctions/app_dimensions.dart';
import '../../../AppFunctions/app_navigation_methods.dart';
import '../../../AppFunctions/app_theme.dart';
import '../../../AppFunctions/utils/currency_formatter.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../../../AppWidgets/app_button.dart';
import '../../../AppWidgets/common_app_bar_widget.dart';
import '../../../AppWidgets/responsive_wrapper.dart';
import '../../../AppWidgets/shimmer/custom_shimmer_widget.dart';
import '../../Templates/data/model/template_config_model.dart';
import '../bloc/invoice_preview/invoice_preview_bloc.dart';
import '../bloc/invoice_preview/invoice_preview_event.dart';
import '../bloc/invoice_preview/invoice_preview_state.dart';
import '../data/model/invoice_model.dart';
import '../data/repo/invoice_repository.dart';
import '../utils/pdf_invoice_generator.dart';

class InvoicePreviewScreen extends StatelessWidget {
  final int invoiceId;
  final InvoiceRepository? repository;

  const InvoicePreviewScreen({super.key, required this.invoiceId, this.repository});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvoicePreviewBloc(invoiceRepository: repository ?? InvoiceRepository())
        ..add(InitializePreviewEvent(invoiceId)),
      child: _InvoicePreviewView(invoiceId: invoiceId),
    );
  }
}

class _InvoicePreviewView extends StatefulWidget {
  final int invoiceId;

  const _InvoicePreviewView({required this.invoiceId});

  @override
  State<_InvoicePreviewView> createState() => _InvoicePreviewViewState();
}

class _InvoicePreviewViewState extends State<_InvoicePreviewView> {
  final TransformationController _transformationController = TransformationController();
  double _currentScale = 1.0;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    setState(() {
      _currentScale = (_currentScale + 0.3).clamp(0.8, 3.0);
      _transformationController.value = Matrix4.diagonal3Values(_currentScale, _currentScale, 1.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _currentScale = (_currentScale - 0.3).clamp(0.8, 3.0);
      _transformationController.value = Matrix4.diagonal3Values(_currentScale, _currentScale, 1.0);
    });
  }

  void _resetZoom() {
    setState(() {
      _currentScale = 1.0;
      _transformationController.value = Matrix4.identity();
    });
  }

  void _openCustomizeModal(BuildContext context, TemplateConfigModel currentConfig) {
    final bloc = context.read<InvoicePreviewBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _TemplateCustomizerSheet(initialConfig: currentConfig),
      ),
    );
  }

  void _openShareOptions(BuildContext context, InvoiceModel invoice, BusinessModel business) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Share Invoice ${invoice.invoiceNumber}', style: AppTypography.headingMedium),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDCFCE7),
                child: Icon(Icons.chat_bubble_outline, color: Color(0xFF16A34A)),
              ),
              title: const Text('Share via WhatsApp Message'),
              subtitle: const Text('Includes formatted invoice summary & payment due details'),
              onTap: () {
                Navigator.pop(ctx);
                final text =
                    '''
Hello ${invoice.customer.name},
Please find details for your invoice *${invoice.invoiceNumber}* dated ${DateFormatter.format(invoice.invoiceDate)} from *${business.name}*.

*Amount Summary:*
Grand Total: ${CurrencyFormatter.format(invoice.grandTotal)}
Balance Due: *${CurrencyFormatter.format(invoice.balanceDue)}*

Thank you for your business!
''';
                SharePlus.instance.share(
                  ShareParams(
                    text: text,
                    subject: 'Invoice ${invoice.invoiceNumber}',
                  ),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primaryContainer,
                child: Icon(Icons.email_outlined, color: AppColors.primary),
              ),
              title: const Text('Send via Email'),
              subtitle: Text('To: ${invoice.customer.email ?? 'Client email'}'),
              onTap: () {
                Navigator.pop(ctx);
                SharePlus.instance.share(
                  ShareParams(
                    text:
                        'Dear ${invoice.customer.name},\n\nAttached is invoice ${invoice.invoiceNumber} for ${CurrencyFormatter.format(invoice.grandTotal)}.\n\nRegards,\n${business.name}',
                    subject: 'Invoice ${invoice.invoiceNumber} from ${business.name}',
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoicePreviewBloc, InvoicePreviewState>(
      builder: (context, state) {
        if (state.isLoading && state.invoice == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Invoice Preview'),
            body: const Padding(
              padding: EdgeInsets.all(24),
              child: CustomShimmerWidget(height: 500, borderRadius: BorderRadius.all(Radius.circular(16))),
            ),
          );
        }

        final invoice = state.invoice;
        final business = state.business;

        if (state.status == InvoicePreviewStatus.failure || invoice == null || business == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: appBarBuilder(context: context, title: 'Invoice Preview'),
            body: Center(child: Text(state.errorMessage ?? 'Unable to render preview')),
          );
        }

        final config = state.templateConfig;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: appBarBuilder(
            context: context,
            title: 'Preview: ${invoice.invoiceNumber}',
            actions: [
              IconButton(
                tooltip: 'Customize Template',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => _openCustomizeModal(context, config),
              ),
              IconButton(
                tooltip: 'Share Invoice',
                icon: const Icon(Icons.share_rounded),
                onPressed: () => _openShareOptions(context, invoice, business),
              ),
            ],
          ),
          body: ResponsiveWrapper(
            maxWidth: 1000,
            child: Stack(
              children: [
                InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 0.8,
                  maxScale: 3.5,
                  panEnabled: true,
                  scaleEnabled: true,
                  child: PdfPreview(
                    key: ValueKey('${config.templateId}_${config.primaryColorHex}_${config.hashCode}'),
                    build: (_) => PdfInvoiceGenerator.generatePdf(
                      invoice: invoice,
                      business: business,
                      config: config,
                    ),
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    canDebug: false,
                    pdfFileName: '${invoice.invoiceNumber}.pdf',
                    loadingWidget: const Center(child: CircularProgressIndicator()),
                  ),
                ),
                Positioned(
                  bottom: 84,
                  right: 16,
                  child: Material(
                    elevation: 4,
                    borderRadius: AppDimensions.roundedFull,
                    color: AppColors.surface.withValues(alpha: 0.94),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Zoom Out',
                            icon: const Icon(Icons.remove_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                            onPressed: _zoomOut,
                          ),
                          InkWell(
                            onTap: _resetZoom,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                '${(_currentScale * 100).round()}%',
                                style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Zoom In',
                            icon: const Icon(Icons.add_rounded, size: 18),
                            visualDensity: VisualDensity.compact,
                            onPressed: _zoomIn,
                          ),
                          if (_currentScale != 1.0)
                            IconButton(
                              tooltip: 'Reset Zoom',
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              visualDensity: VisualDensity.compact,
                              onPressed: _resetZoom,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Done',
                      variant: ButtonVariant.outline,
                      onPressed: () => appNavigationMethods.goBack(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Share / WhatsApp',
                      icon: Icons.share,
                      onPressed: () => _openShareOptions(context, invoice, business),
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
}

class _TemplateCustomizerSheet extends StatelessWidget {
  final TemplateConfigModel initialConfig;

  const _TemplateCustomizerSheet({required this.initialConfig});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoicePreviewBloc, InvoicePreviewState>(
      builder: (context, state) {
        final config = state.templateConfig;
        void updateConfig(TemplateConfigModel next) {
          context.read<InvoicePreviewBloc>().add(UpdatePreviewTemplateConfigEvent(next));
        }

        final colors = [
          0xFF4F46E5, // Indigo
          0xFF0F172A, // Slate Black
          0xFF0284C7, // Ocean Blue
          0xFF047857, // Emerald Green
          0xFFB91C1C, // Crimson Red
          0xFF7C3AED, // Royal Violet
        ];

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customize Invoice Template', style: AppTypography.headingMedium),
                const SizedBox(height: 16),
                Text('Accent Color', style: AppTypography.labelLarge),
                const SizedBox(height: 8),
                Row(
                  children: colors.map((hex) {
                    final selected = config.primaryColorHex == hex;
                    return GestureDetector(
                      onTap: () => updateConfig(config.copyWith(primaryColorHex: hex)),
                      child: Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Color(hex),
                          shape: BoxShape.circle,
                          border: selected ? Border.all(color: Colors.black, width: 3) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Show Business Logo'),
                  value: config.showLogo,
                  onChanged: (val) => updateConfig(config.copyWith(showLogo: val)),
                ),
                SwitchListTile(
                  title: const Text('Show Bank Details'),
                  value: config.showBankDetails,
                  onChanged: (val) => updateConfig(config.copyWith(showBankDetails: val)),
                ),
                SwitchListTile(
                  title: const Text('Show UPI Payment QR'),
                  value: config.showUpiQr,
                  onChanged: (val) => updateConfig(config.copyWith(showUpiQr: val)),
                ),
                SwitchListTile(
                  title: const Text('Show Authorized Signature'),
                  value: config.showSignature,
                  onChanged: (val) => updateConfig(config.copyWith(showSignature: val)),
                ),
                SwitchListTile(
                  title: const Text('Show Terms & Conditions'),
                  value: config.showTerms,
                  onChanged: (val) => updateConfig(config.copyWith(showTerms: val)),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Apply Changes',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
