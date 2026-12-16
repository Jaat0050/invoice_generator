import 'package:equatable/equatable.dart';
import '../../../AppData/userData/model/user_data_model.dart';
import '../data/model/dashboard_stats.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final BusinessModel? business;
  final DashboardStats stats;
  final String? errorMessage;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.business,
    this.stats = const DashboardStats(),
    this.errorMessage,
  });

  bool get isLoading => status == DashboardStatus.loading;

  DashboardState copyWith({
    DashboardStatus? status,
    BusinessModel? business,
    DashboardStats? stats,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      business: business ?? this.business,
      stats: stats ?? this.stats,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, business, stats, errorMessage];
}
