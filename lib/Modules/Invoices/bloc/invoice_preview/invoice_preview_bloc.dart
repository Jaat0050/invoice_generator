import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../AppData/userData/repo/get_user_data.dart';
import '../../../Templates/data/repo/template_repository.dart';
import '../../data/repo/invoice_repository.dart';
import 'invoice_preview_event.dart';
import 'invoice_preview_state.dart';

class InvoicePreviewBloc extends Bloc<InvoicePreviewEvent, InvoicePreviewState> {
  final InvoiceRepository invoiceRepository;
  final TemplateRepository templateRepo;
  final GetUserData userDataRepo;

  InvoicePreviewBloc({
    required this.invoiceRepository,
    TemplateRepository? templateRepo,
    GetUserData? userDataRepo,
  })  : templateRepo = templateRepo ?? templateRepository,
        userDataRepo = userDataRepo ?? getUserData,
        super(const InvoicePreviewState()) {
    on<InitializePreviewEvent>(_onInitialize);
    on<UpdatePreviewTemplateConfigEvent>(_onUpdateConfig);
  }

  Future<void> _onInitialize(InitializePreviewEvent event, Emitter<InvoicePreviewState> emit) async {
    emit(state.copyWith(status: InvoicePreviewStatus.loading, clearError: true));
    try {
      final invoice = await invoiceRepository.getInvoiceById(event.invoiceId);
      final business = await userDataRepo.getActiveBusiness();
      final config = await templateRepo.loadConfig();

      emit(
        state.copyWith(
          status: InvoicePreviewStatus.success,
          invoice: invoice,
          business: business,
          templateConfig: config,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: InvoicePreviewStatus.failure, errorMessage: 'Error loading preview: $e'));
    }
  }

  Future<void> _onUpdateConfig(
    UpdatePreviewTemplateConfigEvent event,
    Emitter<InvoicePreviewState> emit,
  ) async {
    final saved = await templateRepo.saveConfig(event.config);
    emit(state.copyWith(templateConfig: saved));
  }
}
