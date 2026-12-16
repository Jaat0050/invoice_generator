import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppData/local/constants.dart';
import '../../../../AppData/userData/repo/get_user_data.dart';
import '../../../Customers/data/repo/customer_repository.dart';
import '../../../Items/data/repo/item_repository.dart';
import '../../../Settings/data/repo/settings_repository.dart';
import '../../../Templates/data/repo/template_repository.dart';
import '../../data/repo/invoice_repository.dart';
import 'create_invoice_event.dart';
import 'create_invoice_state.dart';

class CreateInvoiceBloc extends Bloc<CreateInvoiceEvent, CreateInvoiceState> {
  final InvoiceRepository invoiceRepository;
  final CustomerRepository customerRepository;
  final ItemRepository itemRepository;
  final SettingsRepository settingsRepository;
  final TemplateRepository templateRepo;
  final GetUserData userDataRepo;

  CreateInvoiceBloc({
    required this.invoiceRepository,
    CustomerRepository? customerRepository,
    ItemRepository? itemRepository,
    SettingsRepository? settingsRepository,
    TemplateRepository? templateRepo,
    GetUserData? userDataRepo,
  })  : customerRepository = customerRepository ?? CustomerRepository(),
        itemRepository = itemRepository ?? ItemRepository(),
        settingsRepository = settingsRepository ?? SettingsRepository(),
        templateRepo = templateRepo ?? templateRepository,
        userDataRepo = userDataRepo ?? getUserData,
        super(const CreateInvoiceState()) {
    on<InitializeCreateInvoiceEvent>(_onInitialize);
    on<RefreshCustomersAndItemsEvent>(_onRefreshCustomersAndItems);
    on<UpdateBusinessSignatureEvent>(_onUpdateSignature);
    on<GenerateInvoiceEvent>(_onGenerateInvoice);
    on<ClearCreateInvoiceFeedbackEvent>(_onClearFeedback);
  }

  Future<void> _onInitialize(InitializeCreateInvoiceEvent event, Emitter<CreateInvoiceState> emit) async {
    emit(state.copyWith(status: CreateInvoiceStatus.loading, clearError: true));
    try {
      final business = await userDataRepo.getActiveBusiness();
      final customers = await customerRepository.getCustomers();
      final items = await itemRepository.getItems();
      final appSettings = await settingsRepository.loadAppSettings();
      final config = await templateRepo.loadConfig();

      emit(
        state.copyWith(
          status: CreateInvoiceStatus.ready,
          business: business,
          customers: customers,
          items: items,
          appSettings: appSettings,
          templateConfig: config,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CreateInvoiceStatus.failure, errorMessage: 'Failed to prepare invoice wizard: $e'));
    }
  }

  Future<void> _onRefreshCustomersAndItems(
    RefreshCustomersAndItemsEvent event,
    Emitter<CreateInvoiceState> emit,
  ) async {
    try {
      final customers = await customerRepository.getCustomers();
      final items = await itemRepository.getItems();
      emit(state.copyWith(customers: customers, items: items));
    } catch (_) {}
  }

  Future<void> _onUpdateSignature(
    UpdateBusinessSignatureEvent event,
    Emitter<CreateInvoiceState> emit,
  ) async {
    final currentBiz = state.business;
    if (currentBiz == null) return;
    try {
      final updated = await userDataRepo.updateBusiness(currentBiz.copyWith(signatureUrl: event.signatureUrl));
      constant.isBusinessChanged = true;
      emit(state.copyWith(business: updated));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to save signature: $e'));
    }
  }

  Future<void> _onGenerateInvoice(GenerateInvoiceEvent event, Emitter<CreateInvoiceState> emit) async {
    emit(state.copyWith(status: CreateInvoiceStatus.buttonLoading, clearError: true));
    try {
      final created = await invoiceRepository.createInvoice(event.invoice);
      constant.isHomeChanged = true;
      constant.isInvoicesChanged = true;
      constant.isCustomersChanged = true;
      constant.isBusinessChanged = true;
      emit(state.copyWith(status: CreateInvoiceStatus.created, createdInvoice: created));
    } catch (e) {
      emit(state.copyWith(status: CreateInvoiceStatus.failure, errorMessage: 'Error generating invoice: $e'));
    }
  }

  void _onClearFeedback(ClearCreateInvoiceFeedbackEvent event, Emitter<CreateInvoiceState> emit) {
    emit(state.copyWith(status: CreateInvoiceStatus.ready, clearError: true));
  }
}
