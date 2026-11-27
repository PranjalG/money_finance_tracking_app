import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/features/accounts/data/account_repository.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_form.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

Future<void> openAddForm(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Add transaction'));
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<int> categoryId(AppDatabase db, String name) async =>
    (await (db.select(db.categories)..where((c) => c.name.equals(name)))
            .getSingle())
        .id;

Future<int> cashId(AppDatabase db) async =>
    (await (db.select(db.accounts)..where((a) => a.name.equals('Cash')))
            .getSingle())
        .id;

void main() {
  testWidgets('add an expense and see it in the list', (tester) async {
    await pumpApp(tester);

    await openAddForm(tester);
    await tester.enterText(field('Amount'), '340');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Food & Dining'));
    await tester.enterText(field('Note (optional)'), 'Blue Tokai coffee');
    await tapVisible(tester, find.text('Save'));

    expect(find.byType(TransactionForm), findsNothing);
    expect(find.text('Transaction added'), findsOneWidget);

    await openTab(tester, 'Transactions');
    expect(find.text('Blue Tokai coffee'), findsOneWidget);
    expect(find.text('- ₹ 340'), findsWidgets);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1 total'), findsOneWidget);
  });

  testWidgets('the form explains what is missing', (tester) async {
    await pumpApp(tester);
    await openAddForm(tester);

    await tapVisible(tester, find.text('Save'));
    expect(find.text('Enter an amount'), findsOneWidget);

    await tester.enterText(field('Amount'), '12.50');
    await tapVisible(tester, find.text('Save'));
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.byType(TransactionForm), findsOneWidget);
  });

  testWidgets('switching to income shows income categories', (tester) async {
    await pumpApp(tester);
    await openAddForm(tester);

    expect(find.widgetWithText(ChoiceChip, 'Groceries'), findsOneWidget);
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Groceries'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Salary'), findsOneWidget);
  });

  testWidgets('a transfer asks for a destination account', (tester) async {
    final app = await pumpApp(tester);
    await AccountRepository(app.database)
        .add(name: 'HDFC Savings', type: AccountType.bank);
    await tester.pumpAndSettle();

    await openAddForm(tester);
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();

    expect(find.text('Category'), findsNothing);
    expect(find.text('From account'), findsOneWidget);
    expect(find.text('To account'), findsOneWidget);
  });

  group('with existing transactions', () {
    late AppDatabase db;

    Future<void> seed(WidgetTester tester) async {
      final app = await pumpApp(tester);
      db = app.database;
      final repo = TransactionRepository(db);
      final now = DateTime.now();
      await repo.add(TransactionDraft(
        type: TransactionType.expense,
        amountMinor: 114000,
        accountId: await cashId(db),
        categoryId: await categoryId(db, 'Groceries'),
        occurredAt: now,
        note: 'Blinkit',
      ));
      await repo.add(TransactionDraft(
        type: TransactionType.income,
        amountMinor: 9500000,
        accountId: await cashId(db),
        categoryId: await categoryId(db, 'Salary'),
        occurredAt: now.subtract(const Duration(days: 1)),
        note: 'Monthly salary',
      ));
      await openTab(tester, 'Transactions');
    }

    testWidgets('groups by day with day totals', (tester) async {
      await seed(tester);

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('- ₹ 1,140'), findsWidgets);
      expect(find.text('+ ₹ 95,000'), findsWidgets);
      expect(find.text('2 total'), findsOneWidget);
    });

    testWidgets('search and type chips filter the list', (tester) async {
      await seed(tester);

      await tester.enterText(field('Search notes or categories'), 'blink');
      await tester.pumpAndSettle();
      expect(find.text('Blinkit'), findsOneWidget);
      expect(find.text('Monthly salary'), findsNothing);

      await tester.enterText(field('Search notes or categories'), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No matching transactions'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Income'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly salary'), findsOneWidget);
      expect(find.text('Blinkit'), findsNothing);
    });

    testWidgets('tap to edit a transaction', (tester) async {
      await seed(tester);

      await tester.tap(find.text('Blinkit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit transaction'), findsOneWidget);
      expect(find.text('1140'), findsOneWidget);

      await tester.enterText(field('Amount'), '1,250.50');
      await tapVisible(tester, find.text('Save changes'));

      expect(find.text('Transaction updated'), findsOneWidget);
      expect(find.text('- ₹ 1,250.50'), findsWidgets);
    });

    testWidgets('swipe to delete, then undo', (tester) async {
      await seed(tester);

      await tester.drag(
        find.widgetWithText(TransactionTile, 'Blinkit'),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('Blinkit'), findsNothing);
      expect(find.text('"Blinkit" deleted'), findsOneWidget);
      expect(await (db.select(db.transactions)).get(), hasLength(1));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Blinkit'), findsOneWidget);
      expect(await (db.select(db.transactions)).get(), hasLength(2));
    });

    testWidgets('delete from the edit form', (tester) async {
      await seed(tester);

      await tester.tap(find.text('Monthly salary'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pumpAndSettle();

      expect(find.byType(TransactionForm), findsNothing);
      expect(find.text('Monthly salary'), findsNothing);
      expect(find.text('"Monthly salary" deleted'), findsOneWidget);
    });
  });
}
