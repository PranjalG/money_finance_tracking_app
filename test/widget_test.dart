import 'package:expense_tracker/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('splash screen navigates to the Home tab', (tester) async {
    await pumpApp(tester, skipSplash: false);

    expect(find.byType(ExpenseTrackerApp), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // The splash timer is 4 seconds.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Your total balance'), findsOneWidget);
  });
}
