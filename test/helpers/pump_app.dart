import 'package:expense_tracker/app/app.dart';
import 'package:expense_tracker/features/settings/data/preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps the full app at [size] (logical pixels) with in-memory settings.
///
/// By default it waits out the splash screen so the test starts on Home.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Map<String, Object> preferences = const {},
  bool skipSplash = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const ExpenseTrackerApp(),
    ),
  );

  if (skipSplash) {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }
  return prefs;
}
