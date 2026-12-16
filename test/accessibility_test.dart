import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_generator/AppWidgets/app_button.dart';
import 'package:invoice_generator/AppWidgets/kpi_card.dart';
import 'package:invoice_generator/Modules/Auth/Login/view/login_screen.dart';
import 'package:invoice_generator/Modules/Dashboard/data/model/dashboard_stats.dart';
import 'package:invoice_generator/Modules/Dashboard/data/repo/dashboard_repository.dart';
import 'package:invoice_generator/Modules/Dashboard/view/dashboard_screen.dart';
import 'package:invoice_generator/Modules/Invoices/data/repo/invoice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _A11yTestInvoiceRepository extends InvoiceRepository {
  @override
  Future<DashboardStats> getDashboardStats() async {
    return const DashboardStats(
      totalSales: 50000.0,
      totalPaid: 35000.0,
      totalPending: 15000.0,
      totalOverdue: 0.0,
      totalInvoicesCount: 4,
      paidInvoicesCount: 3,
      unpaidInvoicesCount: 1,
      overdueInvoicesCount: 0,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('Accessibility Guidelines Tests', () {
    testWidgets('LoginScreen satisfies tap target and labeled target guidelines', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      handle.dispose();
    });

    testWidgets('DashboardScreen satisfies tap target guidelines', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: DashboardScreen(
            repository: DashboardRepository(invoiceRepository: _A11yTestInvoiceRepository()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      handle.dispose();
    });

    testWidgets('Core UI components (AppButton, KPICard) meet tap target & contrast guidelines', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppButton(label: 'Create Invoice', icon: Icons.add, onPressed: () {}),
                  const SizedBox(height: 16),
                  const KPICard(
                    title: 'Total Revenue',
                    amount: '₹1,25,000.00',
                    subtitle: '12 Invoices',
                    icon: Icons.receipt_long_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
    });
  });
}
