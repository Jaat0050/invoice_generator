import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc({required this.repository}) : super(const DashboardState()) {
    on<InitializeDashboardEvent>(_onLoadDashboard);
    on<RefreshDashboardEvent>(_onLoadDashboard);
  }

  Future<void> _onLoadDashboard(DashboardEvent event, Emitter<DashboardState> emit) async {
    emit(state.copyWith(status: DashboardStatus.loading, clearError: true));
    try {
      final bundle = await repository.loadDashboard();
      emit(
        state.copyWith(
          status: DashboardStatus.success,
          business: bundle.business,
          stats: bundle.stats,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DashboardStatus.failure,
          errorMessage: 'Error loading dashboard: $e',
        ),
      );
    }
  }
}
