import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_generator/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('Invoicify app launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const InvoicifyApp());
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsWidgets);
  });
}
