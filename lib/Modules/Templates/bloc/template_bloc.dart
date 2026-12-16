import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../../../AppData/userData/repo/get_user_data.dart';
import '../../Invoices/data/model/invoice_model.dart';
import '../../Invoices/data/repo/invoice_repository.dart';
import '../data/repo/template_repository.dart';
import 'template_event.dart';
import 'template_state.dart';

class TemplateBloc extends Bloc<TemplateEvent, TemplateState> {
  final TemplateRepository repository;
  final InvoiceRepository invoiceRepository;

  TemplateBloc({
    required this.repository,
    InvoiceRepository? invoiceRepository,
  })  : invoiceRepository = invoiceRepository ?? InvoiceRepository(),
        super(TemplateState(config: repository.currentConfig)) {
    on<InitializeTemplateEvent>(_onInitialize);
    on<SelectTemplateStyleEvent>(_onSelectStyle);
    on<SelectTemplateColorEvent>(_onSelectColor);
    on<UpdateTemplateConfigEvent>(_onUpdateConfig);
    on<SaveTemplateConfigEvent>(_onSave);
    on<ClearTemplateNavigationEvent>((e, emit) => emit(state.copyWith(clearNavigation: true)));
  }

  Future<void> _onInitialize(InitializeTemplateEvent event, Emitter<TemplateState> emit) async {
    emit(state.copyWith(status: TemplateStatus.loading, clearErrorMessage: true));
    try {
      final config = await repository.loadConfig();
      BusinessModel business = getUserData.cachedBusiness;
      try {
        business = await getUserData.getActiveBusiness();
      } catch (_) {}

      InvoiceModel? invoice;
      if (event.invoiceId != null) {
        try {
          invoice = await invoiceRepository.getInvoiceById(event.invoiceId!);
        } catch (_) {}
      }

      emit(state.copyWith(
        status: TemplateStatus.success,
        config: config,
        business: business,
        invoice: invoice,
      ));
    } catch (e) {
      emit(state.copyWith(status: TemplateStatus.failure, errorMessage: 'Failed to load templates: $e'));
    }
  }

  void _onSelectStyle(SelectTemplateStyleEvent event, Emitter<TemplateState> emit) {
    final updated = state.config.copyWith(templateId: event.templateId);
    repository.saveConfig(updated);
    emit(state.copyWith(config: updated));
  }

  void _onSelectColor(SelectTemplateColorEvent event, Emitter<TemplateState> emit) {
    final updated = state.config.copyWith(primaryColorHex: event.primaryColorHex);
    repository.saveConfig(updated);
    emit(state.copyWith(config: updated));
  }

  void _onUpdateConfig(UpdateTemplateConfigEvent event, Emitter<TemplateState> emit) {
    repository.saveConfig(event.config);
    emit(state.copyWith(config: event.config));
  }

  Future<void> _onSave(SaveTemplateConfigEvent event, Emitter<TemplateState> emit) async {
    await repository.saveConfig(state.config);
    emit(state.copyWith(navigation: TemplateNavigation.savedAndPop));
  }
}
