import '../../../../AppData/userData/model/user_data_model.dart';
import '../../../../AppData/userData/repo/get_user_data.dart';
import '../../../Invoices/data/repo/invoice_repository.dart';
import '../model/dashboard_stats.dart';

class DashboardDataBundle {
  final BusinessModel business;
  final DashboardStats stats;

  const DashboardDataBundle({
    required this.business,
    required this.stats,
  });
}

class DashboardRepository {
  final InvoiceRepository _invoiceRepository;

  DashboardRepository({InvoiceRepository? invoiceRepository})
      : _invoiceRepository = invoiceRepository ?? InvoiceRepository();

  Future<DashboardDataBundle> loadDashboard() async {
    final business = await getUserData.getActiveBusiness();
    final stats = await _invoiceRepository.getDashboardStats();
    return DashboardDataBundle(business: business, stats: stats);
  }
}
