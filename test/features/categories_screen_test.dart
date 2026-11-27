import 'package:expense_tracker/features/categories/presentation/categories_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

/// The categories list, not the other scrollables still in the tree.
Finder get categoriesList => find
    .descendant(of: find.byType(CategoriesScreen), matching: find.byType(Scrollable))
    .last;

Future<void> openCategories(WidgetTester tester) async {
  await openTab(tester, 'Settings');
  await tester.tap(find.text('Manage categories'));
  await tester.pumpAndSettle();
  expect(find.byType(CategoriesScreen), findsOneWidget);
}

void main() {
  testWidgets('lists expense and income categories', (tester) async {
    await pumpApp(tester);
    await openCategories(tester);

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Salary'), findsNothing);

    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('add a new category', (tester) async {
    await pumpApp(tester);
    await openCategories(tester);

    await tester.tap(find.byTooltip('Add category'));
    await tester.pumpAndSettle();
    expect(find.text('New expense category'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Pets');
    await tester.tap(find.byTooltip('pets'));
    await tester.pumpAndSettle();
    final save = find.text('Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pets'),
      200,
      scrollable: categoriesList,
    );
    expect(find.text('Pets'), findsOneWidget);
  });

  testWidgets('archive and restore a category', (tester) async {
    final app = await pumpApp(tester);
    await openCategories(tester);

    await tester.tap(find.byTooltip('Options for Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Archived'),
      200,
      scrollable: categoriesList,
    );
    expect(find.text('Archived'), findsOneWidget);
    final groceries = await (app.database.select(app.database.categories)
          ..where((c) => c.name.equals('Groceries')))
        .getSingle();
    expect(groceries.isArchived, isTrue);

    await tester.scrollUntilVisible(
      find.byTooltip('Options for Groceries'),
      200,
      scrollable: categoriesList,
    );
    await tester.tap(find.byTooltip('Options for Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.text('Archived'), findsNothing);
  });
}
