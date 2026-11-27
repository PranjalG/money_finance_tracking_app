import 'package:expense_tracker/app/shell/app_bottom_bar.dart';
import 'package:expense_tracker/features/settings/application/theme_mode_controller.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  group('phone layout', () {
    testWidgets('shows the bottom bar with four tabs and no rail', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(AppBottomBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      for (final label in ['Home', 'Transactions', 'Insights', 'Settings']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Your total balance'), findsOneWidget);
    });

    testWidgets('tabs switch screens', (tester) async {
      await pumpApp(tester);

      await openTab(tester, 'Transactions');
      expect(find.text('No transactions yet'), findsOneWidget);

      await openTab(tester, 'Insights');
      expect(find.text('Insights need some data'), findsOneWidget);

      await openTab(tester, 'Settings');
      expect(find.text('Appearance & theme'), findsOneWidget);

      await openTab(tester, 'Home');
      expect(find.text('Your total balance'), findsOneWidget);
    });

    testWidgets('add button opens the transaction form', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.bySemanticsLabel('Add transaction'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionForm), findsOneWidget);
      expect(find.text('Add transaction'), findsWidgets);

      Navigator.of(tester.element(find.byType(TransactionForm))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(TransactionForm), findsNothing);
    });

    testWidgets('choosing Dark in Settings applies and saves it', (
      tester,
    ) async {
      final app = await pumpApp(tester);

      await openTab(tester, 'Settings');
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.text('Appearance & theme'))).brightness,
        Brightness.dark,
      );
      expect(app.preferences.getString(ThemeModeController.storageKey), 'dark');
    });

    testWidgets('a saved theme is restored on launch', (tester) async {
      await pumpApp(
        tester,
        preferences: {ThemeModeController.storageKey: 'light'},
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);
    });
  });

  testWidgets('tablet width uses a navigation rail', (tester) async {
    await pumpApp(tester, size: const Size(800, 1100));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);

    await openTab(tester, 'Settings');
    expect(find.text('Appearance & theme'), findsOneWidget);
  });

  testWidgets('desktop width extends the rail with an add button', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1280, 900));

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.text('Add transaction'), findsOneWidget);
  });
}
