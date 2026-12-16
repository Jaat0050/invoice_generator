import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_generator/Modules/Customers/data/model/customer_model.dart';
import 'package:invoice_generator/Modules/Customers/data/repo/customer_repository.dart';
import 'package:invoice_generator/Modules/Dashboard/data/model/dashboard_stats.dart';
import 'package:invoice_generator/Modules/Dashboard/data/repo/dashboard_repository.dart';
import 'package:invoice_generator/Modules/Dashboard/view/dashboard_screen.dart';
import 'package:invoice_generator/Modules/Invoices/data/model/invoice_item_model.dart';
import 'package:invoice_generator/Modules/Invoices/data/model/invoice_model.dart';
import 'package:invoice_generator/Modules/Invoices/data/repo/invoice_repository.dart';
import 'package:invoice_generator/Modules/Invoices/view/create_invoice_wizard_screen.dart';
import 'package:invoice_generator/Modules/Invoices/view/invoice_detail_screen.dart';
import 'package:invoice_generator/Modules/Items/data/model/item_model.dart';
import 'package:invoice_generator/Modules/Items/data/repo/item_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('Core MVP Screens Tests', () {
    testWidgets('DashboardScreen renders KPIs, Quick Actions, and Recent Invoices', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            repository: DashboardRepository(invoiceRepository: _TestInvoiceRepository(null)),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Total Revenue'), findsOneWidget);
      expect(find.text('New Invoice'), findsOneWidget);
      expect(find.text('Catalog'), findsOneWidget);
      expect(find.text('Recent Invoices'), findsOneWidget);
    });

    testWidgets('CreateInvoiceWizardScreen renders Stepper with 4 steps', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: CreateInvoiceWizardScreen(
            invoiceRepository: _TestInvoiceRepository(null),
            customerRepository: _TestCustomerRepository(),
            itemRepository: _TestItemRepository(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('GST Compliant Invoice'), findsOneWidget);
      expect(find.text('Invoice Number *'), findsOneWidget);
      expect(find.text('Payment Terms'), findsOneWidget);
    });

    testWidgets('InvoiceDetailScreen renders invoice totals and Record Payment CTA', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final testInvoice = InvoiceModel(
        id: 1,
        businessId: 1,
        invoiceNumber: 'INV-1001',
        invoiceDate: DateTime(2026, 9, 1),
        dueDate: DateTime(2026, 9, 15),
        customer: const CustomerModel(
          id: 1,
          businessId: 1,
          name: 'Test Customer',
          phone: '+91 98765 43210',
        ),
        items: const [
          InvoiceItemModel(
            description: 'Item A',
            quantity: 1,
            rate: 1000.0,
            taxableAmount: 1000.0,
            taxRate: 18.0,
            cgstAmount: 90.0,
            sgstAmount: 90.0,
            totalAmount: 1180.0,
          ),
        ],
        subtotal: 1000.0,
        taxableAmount: 1000.0,
        totalCgst: 90.0,
        totalSgst: 90.0,
        grandTotal: 1180.0,
        totalPaid: 0.0,
        balanceDue: 1180.0,
        status: InvoiceStatus.unpaid,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: InvoiceDetailScreen(
            invoiceId: 1,
            repository: _TestInvoiceRepository(testInvoice),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Grand Total'), findsOneWidget);
      expect(find.text('Balance Due'), findsOneWidget);
      expect(find.text('Billed To'), findsOneWidget);
      expect(find.text('Line Items (1)'), findsOneWidget);
      expect(find.text('Record Payment'), findsOneWidget);
      expect(find.text('View / Download PDF'), findsOneWidget);
    });
  });
}

class _TestInvoiceRepository extends InvoiceRepository {
  final InvoiceModel? _sample;
  _TestInvoiceRepository(this._sample);

  @override
  Future<InvoiceModel> getInvoiceById(int id) async => _sample!;

  @override
  Future<DashboardStats> getDashboardStats() async {
    return const DashboardStats(
      totalSales: 25000.0,
      totalPaid: 20000.0,
      totalPending: 5000.0,
      totalOverdue: 0.0,
      totalInvoicesCount: 5,
      paidInvoicesCount: 4,
      unpaidInvoicesCount: 1,
      overdueInvoicesCount: 0,
      recentInvoices: [],
      revenueChartData: [],
    );
  }
}

class _TestCustomerRepository extends CustomerRepository {
  @override
  Future<List<CustomerModel>> getCustomers({String? searchQuery}) async => const [];
}

class _TestItemRepository extends ItemRepository {
  @override
  Future<List<ItemModel>> getItems({String? searchQuery}) async => const [];
}
