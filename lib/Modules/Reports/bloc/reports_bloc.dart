import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../AppFunctions/utils/date_formatter.dart';
import '../data/model/report_filter.dart';
import '../data/repo/reports_repository.dart';
import 'reports_event.dart';
import 'reports_state.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final ReportsRepository repository;

  ReportsBloc({required this.repository}) : super(ReportsState.initial()) {
    on<InitializeReportsEvent>(_onLoad);
    on<SelectReportPresetEvent>(_onSelectPreset);
    on<ShareReportSummaryEvent>(_onShareSummary);
    on<ExportReportCsvEvent>(_onExportCsv);
    on<ClearReportsShareEvent>((e, emit) => emit(state.copyWith(clearShare: true, clearErrorMessage: true)));
  }

  Future<void> _onLoad(InitializeReportsEvent event, Emitter<ReportsState> emit) async {
    emit(state.copyWith(status: ReportsStatus.loading, clearErrorMessage: true));
    try {
      final data = await repository.getReport(state.filter);
      emit(state.copyWith(status: ReportsStatus.success, reportData: data));
    } catch (e) {
      emit(state.copyWith(status: ReportsStatus.failure, errorMessage: 'Error loading report: $e'));
    }
  }

  Future<void> _onSelectPreset(SelectReportPresetEvent event, Emitter<ReportsState> emit) async {
    final newFilter = ReportFilter.fromPreset(event.preset);
    emit(state.copyWith(status: ReportsStatus.loading, filter: newFilter, clearErrorMessage: true));
    try {
      final data = await repository.getReport(newFilter);
      emit(state.copyWith(status: ReportsStatus.success, reportData: data));
    } catch (e) {
      emit(state.copyWith(status: ReportsStatus.failure, errorMessage: 'Error loading report: $e'));
    }
  }

  Future<void> _onShareSummary(ShareReportSummaryEvent event, Emitter<ReportsState> emit) async {
    try {
      final text = await repository.generateShareableSummary(state.filter);
      emit(state.copyWith(shareText: text, shareSubject: 'Business Financial Summary'));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to prepare summary: $e'));
    }
  }

  Future<void> _onExportCsv(ExportReportCsvEvent event, Emitter<ReportsState> emit) async {
    try {
      final csv = await repository.exportReportCsv(state.filter);
      emit(
        state.copyWith(
          shareText: csv,
          shareSubject: 'Invoice_Report_${DateFormatter.toIso(DateTime.now())}.csv',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to export CSV: $e'));
    }
  }
}
