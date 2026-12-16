import 'package:equatable/equatable.dart';
import '../data/model/report_filter.dart';

enum ReportsStatus { initial, loading, buttonLoading, success, failure }

class ReportsState extends Equatable {
  final ReportsStatus status;
  final ReportFilter filter;
  final ComprehensiveReportData? reportData;
  final String? shareText;
  final String? shareSubject;
  final String? errorMessage;

  const ReportsState({
    this.status = ReportsStatus.initial,
    required this.filter,
    this.reportData,
    this.shareText,
    this.shareSubject,
    this.errorMessage,
  });

  factory ReportsState.initial() => ReportsState(
        filter: ReportFilter.fromPreset(ReportDateRangePreset.thisMonth),
      );

  bool get isLoading => status == ReportsStatus.loading;

  ReportsState copyWith({
    ReportsStatus? status,
    ReportFilter? filter,
    ComprehensiveReportData? reportData,
    String? shareText,
    String? shareSubject,
    String? errorMessage,
    bool clearShare = false,
    bool clearErrorMessage = false,
  }) {
    return ReportsState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      reportData: reportData ?? this.reportData,
      shareText: clearShare ? null : (shareText ?? this.shareText),
      shareSubject: clearShare ? null : (shareSubject ?? this.shareSubject),
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, filter, reportData, shareText, shareSubject, errorMessage];
}
