import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/features/budgets/data/budget_repository.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository budgets;
  late TransactionRepository transactions;
  late int cashId;
  late int groceriesId;
  late int diningId;

  setUp(() async {
    db = createTestDatabase();
    budgets = BudgetRepository(db);
    transactions = TransactionRepository(db);
    cashId = (await cashAccount(db)).id;
    groceriesId = (await categoryNamed(db, 'Groceries')).id;
    diningId = (await categoryNamed(db, 'Food & Dining')).id;
  });

  Future<void> spend(int amount, int categoryId, DateTime at) =>
      transactions.add(TransactionDraft(
        type: TransactionType.expense,
        amountMinor: amount,
        accountId: cashId,
        categoryId: categoryId,
        occurredAt: at,
      ));

  test('progress counts only this month, per category and overall', () async {
    await budgets.setBudget(amountMinor: 6000000);
    await budgets.setBudget(categoryId: groceriesId, amountMinor: 2000000);
    await budgets.setBudget(categoryId: diningId, amountMinor: 1500000);

    await spend(1440000, groceriesId, DateTime(2026, 11, 5));
    await spend(1480000, diningId, DateTime(2026, 11, 20));
    await spend(900000, groceriesId, DateTime(2026, 10, 30)); // last month

    final progress = await budgets.watchProgress(DateTime(2026, 11, 15)).first;
    expect(
      progress.map((p) => (p.category?.name, p.spentMinor, p.status)),
      [
        (null, 2920000, BudgetStatus.onTrack),
        ('Food & Dining', 1480000, BudgetStatus.nearLimit),
        ('Groceries', 1440000, BudgetStatus.onTrack),
      ],
    );
    expect(progress[2].remainingMinor, 560000);
    expect(progress[2].fraction, closeTo(0.72, 0.0001));
  });

  test('going over a budget reports over', () async {
    await budgets.setBudget(categoryId: diningId, amountMinor: 10000);
    await spend(12000, diningId, DateTime(2026, 11, 1));
    final progress = await budgets.watchProgress(DateTime(2026, 11)).first;
    expect(progress.single.status, BudgetStatus.over);
    expect(progress.single.remainingMinor, -2000);
  });

  test('setting a budget again replaces it', () async {
    await budgets.setBudget(amountMinor: 100);
    await budgets.setBudget(amountMinor: 200);
    await budgets.setBudget(categoryId: groceriesId, amountMinor: 300);
    await budgets.setBudget(categoryId: groceriesId, amountMinor: 400);

    final rows = await db.select(db.budgets).get();
    expect(rows.map((b) => b.amountMinor), unorderedEquals([200, 400]));
  });

  test('rejects zero amounts and income categories', () async {
    final salaryId = (await categoryNamed(db, 'Salary')).id;
    await expectLater(
      budgets.setBudget(amountMinor: 0),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      budgets.setBudget(categoryId: salaryId, amountMinor: 100),
      throwsA(isA<ValidationException>()),
    );
  });

  test('progress updates when spending is added', () async {
    await budgets.setBudget(categoryId: groceriesId, amountMinor: 10000);
    final spent = budgets
        .watchProgress(DateTime(2026, 11))
        .map((list) => list.single.spentMinor);
    final expectation = expectLater(spent, emitsInOrder([0, 2500]));
    await Future<void>.delayed(Duration.zero);
    await spend(2500, groceriesId, DateTime(2026, 11, 3));
    await expectation;
  });

  test('remove deletes the budget', () async {
    await budgets.setBudget(amountMinor: 100);
    final id = (await db.select(db.budgets).getSingle()).id;
    await budgets.remove(id);
    expect(await budgets.watchProgress(DateTime(2026, 11)).first, isEmpty);
  });
}
