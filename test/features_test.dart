import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_generator/Modules/Settings/view/app_settings_screen.dart';
import 'package:invoice_generator/Modules/Settings/view/bank_upi_settings_screen.dart';
import 'package:invoice_generator/Modules/Settings/view/business_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('Settings & Profile Features Tests', () {
    testWidgets('BusinessProfileScreen renders and displays initial values', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: BusinessProfileScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Business Profile'), findsOneWidget);
      expect(find.text('Business Name *'), findsOneWidget);
      expect(find.text('My Business'), findsWidgets);
      expect(find.text('Save Business Profile'), findsOneWidget);
    });

    testWidgets('BankUpiSettingsScreen renders and displays UPI fields', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: BankUpiSettingsScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Bank & UPI Settings'), findsOneWidget);
      expect(find.text('UPI ID (VPA) for Dynamic QR Codes'), findsOneWidget);
      expect(find.text('Bank Name'), findsOneWidget);
      expect(find.text('Save Payment Details'), findsOneWidget);
    });

    testWidgets('AppSettingsScreen renders preferences toggles and terms', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppSettingsScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('Auto Round-Off Grand Total'), findsOneWidget);
      expect(find.text('Indian Numbering Format (₹1,00,000)'), findsOneWidget);
      expect(find.text('Save Preferences'), findsOneWidget);
    });
  });
}
