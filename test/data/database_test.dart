import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());

  test('a new database has the default categories and a Cash account',
      () async {
    final categories = await db.select(db.categories).get();
    final expense = categories.where((c) => c.kind == CategoryKind.expense);
    final income = categories.where((c) => c.kind == CategoryKind.income);
    expect(expense, hasLength(10));
    expect(income, hasLength(5));
    expect(categories.map((c) => c.name), containsAll(['Groceries', 'Salary']));

    final accounts = await db.select(db.accounts).get();
    expect(accounts.single.name, 'Cash');
    expect(accounts.single.type, AccountType.cash);
  });

  test('foreign keys are enforced', () async {
    final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(result.data.values.single, 1);

    await expectLater(
      db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              type: TransactionType.expense,
              amountMinor: 100,
              accountId: 999,
              categoryId: const Value(1),
              occurredAt: DateTime(2026, 11, 1),
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  group('database rejects invalid rows even without the repository', () {
    late AccountRecord cash;
    late CategoryRecord groceries;

    setUp(() async {
      cash = await cashAccount(db);
      groceries = await categoryNamed(db, 'Groceries');
    });

    Future<void> insert(TransactionsCompanion row) =>
        db.into(db.transactions).insert(row);

    test('zero amount', () async {
      await expectLater(
        insert(
          TransactionsCompanion.insert(
            type: TransactionType.expense,
            amountMinor: 0,
            accountId: cash.id,
            categoryId: Value(groceries.id),
            occurredAt: DateTime(2026, 11, 1),
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('expense without a category', () async {
      await expectLater(
        insert(
          TransactionsCompanion.insert(
            type: TransactionType.expense,
            amountMinor: 100,
            accountId: cash.id,
            occurredAt: DateTime(2026, 11, 1),
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('transfer to the same account', () async {
      await expectLater(
        insert(
          TransactionsCompanion.insert(
            type: TransactionType.transfer,
            amountMinor: 100,
            accountId: cash.id,
            toAccountId: Value(cash.id),
            occurredAt: DateTime(2026, 11, 1),
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
