import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/features/accounts/data/account_repository.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repo;
  late int cashId;
  late int bankId;
  late int groceriesId;
  late int diningId;
  late int salaryId;

  setUp(() async {
    db = createTestDatabase();
    repo = TransactionRepository(db);
    cashId = (await cashAccount(db)).id;
    bankId = await AccountRepository(db)
        .add(name: 'HDFC Savings', type: AccountType.bank);
    groceriesId = (await categoryNamed(db, 'Groceries')).id;
    diningId = (await categoryNamed(db, 'Food & Dining')).id;
    salaryId = (await categoryNamed(db, 'Salary')).id;
  });

  TransactionDraft expense(
    int amount,
    DateTime at, {
    int? category,
    String? note,
  }) => TransactionDraft(
    type: TransactionType.expense,
    amountMinor: amount,
    accountId: cashId,
    categoryId: category ?? groceriesId,
    occurredAt: at,
    note: note,
  );

  group('validation', () {
    Future<void> expectInvalid(TransactionDraft draft) =>
        expectLater(repo.add(draft), throwsA(isA<ValidationException>()));

    test('rejects a zero amount', () async {
      await expectInvalid(expense(0, DateTime(2026, 11, 1)));
    });

    test('rejects an expense with an income category', () async {
      await expectInvalid(
        expense(100, DateTime(2026, 11, 1), category: salaryId),
      );
    });

    test('rejects an unknown account', () async {
      await expectInvalid(
        TransactionDraft(
          type: TransactionType.expense,
          amountMinor: 100,
          accountId: 999,
          categoryId: groceriesId,
          occurredAt: DateTime(2026, 11, 1),
        ),
      );
    });

    test('rejects transfers without two different accounts', () async {
      TransactionDraft base(int? to) => TransactionDraft(
        type: TransactionType.transfer,
        amountMinor: 100,
        accountId: cashId,
        toAccountId: to,
        occurredAt: DateTime(2026, 11, 1),
      );
      await expectInvalid(base(null));
      await expectInvalid(base(cashId));
    });

    test('rejects a category on a transfer', () async {
      await expectInvalid(
        TransactionDraft(
          type: TransactionType.transfer,
          amountMinor: 100,
          accountId: cashId,
          toAccountId: bankId,
          categoryId: groceriesId,
          occurredAt: DateTime(2026, 11, 1),
        ),
      );
    });
  });

  test('add stores a trimmed note, and an empty note as null', () async {
    final id = await repo.add(
      expense(100, DateTime(2026, 11, 1), note: '  Milk  '),
    );
    final blankId = await repo.add(
      expense(100, DateTime(2026, 11, 1), note: '   '),
    );
    expect((await repo.findById(id))!.note, 'Milk');
    expect((await repo.findById(blankId))!.note, isNull);
  });

  group('watch', () {
    setUp(() async {
      await repo.add(
        expense(
          34000,
          DateTime(2026, 10, 31, 22),
          category: diningId,
          note: 'Blue Tokai coffee',
        ),
      );
      await repo.add(
        expense(342000, DateTime(2026, 11, 2, 16), note: "Nature's Basket"),
      );
      await repo.add(
        TransactionDraft(
          type: TransactionType.income,
          amountMinor: 9500000,
          accountId: bankId,
          categoryId: salaryId,
          occurredAt: DateTime(2026, 11, 1, 10),
          note: 'October salary',
        ),
      );
      await repo.add(
        TransactionDraft(
          type: TransactionType.transfer,
          amountMinor: 500000,
          accountId: bankId,
          toAccountId: cashId,
          occurredAt: DateTime(2026, 11, 3),
        ),
      );
    });

    test('returns newest first with account and category resolved', () async {
      final all = await repo.watch().first;
      expect(all.map((t) => t.record.amountMinor), [
        500000,
        342000,
        9500000,
        34000,
      ]);

      final transfer = all.first;
      expect(transfer.account.name, 'HDFC Savings');
      expect(transfer.toAccount!.name, 'Cash');
      expect(transfer.category, isNull);
      expect(all[1].category!.name, 'Groceries');
    });

    test('filters by date range, type, category and account', () async {
      final nov = monthRange(DateTime(2026, 11));
      Future<List<int>> amounts(TransactionFilter f) async =>
          (await repo.watch(f).first).map((t) => t.record.amountMinor).toList();

      expect(await amounts(TransactionFilter(from: nov.from, to: nov.to)), [
        500000,
        342000,
        9500000,
      ]);
      expect(
        await amounts(const TransactionFilter(type: TransactionType.expense)),
        [342000, 34000],
      );
      expect(await amounts(TransactionFilter(categoryId: diningId)), [34000]);
      // Cash: two expenses plus the incoming transfer.
      expect(await amounts(TransactionFilter(accountId: cashId)), [
        500000,
        342000,
        34000,
      ]);
      expect(await amounts(const TransactionFilter(limit: 2)), [
        500000,
        342000,
      ]);
    });

    test('search matches note and category name, case-insensitively', () async {
      Future<List<int>> amounts(String search) async =>
          (await repo.watch(TransactionFilter(search: search)).first)
              .map((t) => t.record.amountMinor)
              .toList();

      expect(await amounts('blue tokai'), [34000]);
      expect(await amounts('GROCER'), [342000]);
      expect(await amounts("nature's"), [342000]);
      // Wildcard characters are matched literally.
      expect(await amounts('%'), isEmpty);
      expect(await amounts('_'), isEmpty);
    });

    test('emits again when data changes', () async {
      final stream = repo.watch(
        const TransactionFilter(type: TransactionType.expense),
      );
      final counts = stream.map((list) => list.length);
      final expectation = expectLater(counts, emitsInOrder([2, 3]));
      await Future<void>.delayed(Duration.zero);
      await repo.add(expense(100, DateTime(2026, 11, 5)));
      await expectation;
    });
  });

  test('update changes the row and validates it', () async {
    final id = await repo.add(expense(100, DateTime(2026, 11, 1)));
    await repo.update(
      id,
      expense(250, DateTime(2026, 11, 2), category: diningId),
    );

    final updated = (await repo.findById(id))!;
    expect(updated.amountMinor, 250);
    expect(updated.categoryId, diningId);
    expect(updated.occurredAt, DateTime(2026, 11, 2));

    await expectLater(
      repo.update(id, expense(0, DateTime(2026, 11, 2))),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      repo.update(999, expense(100, DateTime(2026, 11, 2))),
      throwsA(isA<ValidationException>()),
    );
  });

  test('delete returns the row and restore puts it back unchanged', () async {
    final id = await repo.add(
      expense(777, DateTime(2026, 11, 1), note: 'Undo me'),
    );
    final original = (await repo.findById(id))!;

    final deleted = await repo.delete(id);
    expect(deleted, original);
    expect(await repo.findById(id), isNull);
    expect(await repo.delete(id), isNull);

    await repo.restore(deleted!);
    expect(await repo.findById(id), original);
  });

  group('aggregates', () {
    final nov = monthRange(DateTime(2026, 11));

    setUp(() async {
      await repo.add(expense(10000, DateTime(2026, 11, 1, 9)));
      await repo.add(
        expense(5000, DateTime(2026, 11, 1, 20), category: diningId),
      );
      await repo.add(expense(20000, DateTime(2026, 11, 3), category: diningId));
      await repo.add(expense(99900, DateTime(2026, 10, 31, 23, 59))); // October
      await repo.add(
        TransactionDraft(
          type: TransactionType.income,
          amountMinor: 100000,
          accountId: cashId,
          categoryId: salaryId,
          occurredAt: DateTime(2026, 11, 2),
        ),
      );
      await repo.add(
        TransactionDraft(
          type: TransactionType.transfer,
          amountMinor: 70000,
          accountId: cashId,
          toAccountId: bankId,
          occurredAt: DateTime(2026, 11, 2),
        ),
      );
    });

    test('period totals exclude transfers and other months', () async {
      expect(
        await repo.watchTotals(nov).first,
        const PeriodTotals(incomeMinor: 100000, expenseMinor: 35000),
      );
      expect((await repo.watchTotals(nov).first).netMinor, 65000);
    });

    test('a period with no transactions totals zero', () async {
      expect(
        await repo.watchTotals(monthRange(DateTime(2025))).first,
        const PeriodTotals(),
      );
    });

    test('daily totals cover every day in the range', () async {
      final days = await repo.watchDailyTotals((
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 5),
      )).first;
      expect(days.map((d) => d.date), [
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 3),
        DateTime(2026, 11, 4),
      ]);
      expect(days.map((d) => d.totals.expenseMinor), [15000, 0, 20000, 0]);
      expect(days.map((d) => d.totals.incomeMinor), [0, 100000, 0, 0]);
    });

    test('category totals are grouped and sorted largest first', () async {
      final totals = await repo.watchCategoryTotals(nov).first;
      expect(totals.map((t) => (t.category.name, t.totalMinor)), [
        ('Food & Dining', 25000),
        ('Groceries', 10000),
      ]);

      final income = await repo
          .watchCategoryTotals(nov, type: TransactionType.income)
          .first;
      expect(income.single.category.name, 'Salary');
    });
  });
}
