import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:expense_tracker/app/app.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/database/database_provider.dart';
import 'package:expense_tracker/features/settings/data/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What [pumpApp] hands back to a test.
typedef PumpedApp = ({SharedPreferences preferences, AppDatabase database});

/// Pumps the full app at [size] (logical pixels) with in-memory settings and
/// an in-memory database holding the default data.
///
/// By default it waits out the splash screen so the test starts on Home.
Future<PumpedApp> pumpApp(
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

  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final database = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const ExpenseTrackerApp(),
    ),
  );
  addTearDown(() async {
    // Unmount first so stream listeners are gone before the database closes.
    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  if (skipSplash) {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }
  return (preferences: prefs, database: database);
}

/// Taps a navigation tab, in the bottom bar or the navigation rail.
Future<void> openTab(WidgetTester tester, String label) async {
  final bar = find.byWidgetPredicate(
    (w) => w is NavigationRail || w.runtimeType.toString() == 'AppBottomBar',
  );
  await tester.tap(find.descendant(of: bar, matching: find.text(label)));
  await tester.pumpAndSettle();
}
