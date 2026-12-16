import 'package:equatable/equatable.dart';
import '../data/model/report_filter.dart';

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

class InitializeReportsEvent extends ReportsEvent {
  const InitializeReportsEvent();
}

class SelectReportPresetEvent extends ReportsEvent {
  final ReportDateRangePreset preset;

  const SelectReportPresetEvent(this.preset);

  @override
  List<Object?> get props => [preset];
}

class ShareReportSummaryEvent extends ReportsEvent {
  const ShareReportSummaryEvent();
}

class ExportReportCsvEvent extends ReportsEvent {
  const ExportReportCsvEvent();
}

class ClearReportsShareEvent extends ReportsEvent {
  const ClearReportsShareEvent();
}
