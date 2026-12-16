import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_generator/Modules/Templates/bloc/template_bloc.dart';
import 'package:invoice_generator/Modules/Templates/bloc/template_event.dart';
import 'package:invoice_generator/Modules/Templates/data/model/template_config_model.dart';
import 'package:invoice_generator/Modules/Templates/data/repo/template_repository.dart';
import 'package:invoice_generator/Modules/Templates/view/template_selector_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('TemplateBloc Tests', () {
    test('Defaults and state updates work as expected', () async {
      final repo = TemplateRepository();
      await repo.saveConfig(const TemplateConfigModel());
      final bloc = TemplateBloc(repository: repo);
      addTearDown(bloc.close);

      expect(bloc.state.config.templateId, 'classic');
      expect(bloc.state.config.primaryColorHex, 0xFF4F46E5);
      expect(bloc.state.config.showLogo, true);
      expect(bloc.state.config.showSignature, true);

      bloc.add(const SelectTemplateStyleEvent('modern'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.config.templateId, 'modern');

      bloc.add(const SelectTemplateColorEvent(0xFF059669));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.config.primaryColorHex, 0xFF059669);

      bloc.add(
        UpdateTemplateConfigEvent(
          bloc.state.config.copyWith(showLogo: false, showUpiQr: false),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.config.showLogo, false);
      expect(bloc.state.config.showUpiQr, false);
      expect(bloc.state.config.showSignature, true);
    });
  });

  group('TemplateSelectorScreen Widget Tests', () {
    testWidgets('Renders responsive layout on mobile screen (<768px) with tabs', (tester) async {
      tester.view.physicalSize = const Size(400, 850);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: TemplateSelectorScreen(),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Invoice Templates & Design'), findsOneWidget);
      expect(find.text('Customize'), findsOneWidget);
      expect(find.text('Live Preview'), findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
      expect(find.text('1. Select Layout Style'.toUpperCase()), findsOneWidget);
      expect(find.text('Classic Corporate'), findsOneWidget);
      expect(find.text('Modern Slate'), findsOneWidget);
    });

    testWidgets('Renders split side-by-side view on tablet/desktop screen (>=768px)', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          home: TemplateSelectorScreen(),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Invoice Templates & Design'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('1. Select Layout Style'.toUpperCase()), findsOneWidget);
      expect(find.text('2. Brand Accent Color'.toUpperCase()), findsOneWidget);
    });
  });
}
