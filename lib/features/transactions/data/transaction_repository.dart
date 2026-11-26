import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/database/database_provider.dart';
import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(appDatabaseProvider)),
);

class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;

  $TransactionsTable get _transactions => _db.transactions;

  /// Newest first, with account and category resolved.
  Stream<List<TransactionDetails>> watch([
    TransactionFilter filter = const TransactionFilter(),
  ]) {
    final t = _transactions;
    final toAccounts = _db.alias(_db.accounts, 'to_account');

    final query = _db.select(t).join([
      innerJoin(_db.accounts, _db.accounts.id.equalsExp(t.accountId)),
      leftOuterJoin(toAccounts, toAccounts.id.equalsExp(t.toAccountId)),
      leftOuterJoin(_db.categories, _db.categories.id.equalsExp(t.categoryId)),
    ]);

    final search = filter.search?.trim().toLowerCase();
    query
      ..where(
        Expression.and([
          _inRange(from: filter.from, to: filter.to),
          if (filter.type != null) t.type.equalsValue(filter.type),
          if (filter.categoryId != null) t.categoryId.equals(filter.categoryId!),
          if (filter.accountId != null)
            t.accountId.equals(filter.accountId!) |
                t.toAccountId.equals(filter.accountId!),
          if (search != null && search.isNotEmpty)
            _contains(t.note, search) | _contains(_db.categories.name, search),
        ]),
      )
      ..orderBy([OrderingTerm.desc(t.occurredAt), OrderingTerm.desc(t.id)]);
    if (filter.limit != null) query.limit(filter.limit!);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              TransactionDetails(
                record: row.readTable(t),
                account: row.readTable(_db.accounts),
                toAccount: row.readTableOrNull(toAccounts),
                category: row.readTableOrNull(_db.categories),
              ),
          ],
        );
  }

  Future<TransactionRecord?> findById(int id) =>
      (_db.select(_transactions)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<int> add(TransactionDraft draft) async {
    await _validate(draft);
    return _db.into(_transactions).insert(
          TransactionsCompanion.insert(
            type: draft.type,
            amountMinor: draft.amountMinor,
            accountId: draft.accountId,
            toAccountId: Value(draft.toAccountId),
            categoryId: Value(draft.categoryId),
            occurredAt: draft.occurredAt,
            note: Value(_cleanNote(draft.note)),
          ),
        );
  }

  Future<void> update(int id, TransactionDraft draft) async {
    await _validate(draft);
    final changed =
        await (_db.update(_transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        type: Value(draft.type),
        amountMinor: Value(draft.amountMinor),
        accountId: Value(draft.accountId),
        toAccountId: Value(draft.toAccountId),
        categoryId: Value(draft.categoryId),
        occurredAt: Value(draft.occurredAt),
        note: Value(_cleanNote(draft.note)),
        updatedAt: Value(DateTime.now()),
      ),
    );
    if (changed == 0) {
      throw ValidationException('Transaction $id no longer exists.');
    }
  }

  /// Deletes a transaction and returns it, so the caller can offer undo
  /// with [restore].
  Future<TransactionRecord?> delete(int id) {
    return _db.transaction(() async {
      final existing = await findById(id);
      if (existing != null) {
        await (_db.delete(_transactions)..where((t) => t.id.equals(id))).go();
      }
      return existing;
    });
  }

  /// Puts back a transaction removed by [delete], with its original id.
  Future<void> restore(TransactionRecord record) =>
      _db.into(_transactions).insert(record.toCompanion(true));

  /// Income and expense totals in a period.
  Stream<PeriodTotals> watchTotals(DateRange range) {
    final t = _transactions;
    final total = t.amountMinor.sum();
    final query = _db.selectOnly(t)
      ..addColumns([t.type, total])
      ..where(
        _inRange(from: range.from, to: range.to) &
            t.type.isInValues([TransactionType.income, TransactionType.expense]),
      )
      ..groupBy([t.type]);

    return query.watch().map((rows) {
      var income = 0;
      var expense = 0;
      for (final row in rows) {
        final amount = row.read(total) ?? 0;
        switch (TransactionType.values.byName(row.read(t.type)!)) {
          case TransactionType.income:
            income = amount;
          case TransactionType.expense:
            expense = amount;
          case TransactionType.transfer:
            break;
        }
      }
      return PeriodTotals(incomeMinor: income, expenseMinor: expense);
    });
  }

  /// Totals for every day in [range], including days with no transactions.
  Stream<List<DailyTotals>> watchDailyTotals(DateRange range) {
    final t = _transactions;
    final query = _db.select(t)
      ..where(
        (t) =>
            _inRange(from: range.from, to: range.to) &
            t.type.isInValues([TransactionType.income, TransactionType.expense]),
      );

    return query.watch().map((records) {
      final income = <DateTime, int>{};
      final expense = <DateTime, int>{};
      for (final record in records) {
        final day = dateOnly(record.occurredAt);
        final bucket =
            record.type == TransactionType.income ? income : expense;
        bucket[day] = (bucket[day] ?? 0) + record.amountMinor;
      }
      return [
        for (final day in daysIn(range))
          DailyTotals(
            date: day,
            totals: PeriodTotals(
              incomeMinor: income[day] ?? 0,
              expenseMinor: expense[day] ?? 0,
            ),
          ),
      ];
    });
  }

  /// Spending (or income) per category in [range], largest first.
  Stream<List<CategoryTotal>> watchCategoryTotals(
    DateRange range, {
    TransactionType type = TransactionType.expense,
  }) {
    final t = _transactions;
    final c = _db.categories;
    final total = t.amountMinor.sum();

    final query = _db.select(c).join([
      innerJoin(t, t.categoryId.equalsExp(c.id), useColumns: false),
    ])
      ..addColumns([total])
      ..where(_inRange(from: range.from, to: range.to) & t.type.equalsValue(type))
      ..groupBy([c.id])
      ..orderBy([OrderingTerm.desc(total)]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              CategoryTotal(
                category: row.readTable(c),
                totalMinor: row.read(total) ?? 0,
              ),
          ],
        );
  }

  Expression<bool> _inRange({DateTime? from, DateTime? to}) {
    final t = _transactions;
    return Expression.and([
      if (from != null) t.occurredAt.isBiggerOrEqualValue(from),
      if (to != null) t.occurredAt.isSmallerThanValue(to),
    ]);
  }

  /// Case-insensitive substring match. Uses `instr` with a bound value, so
  /// characters like `%` and `_` in the search text match literally.
  static Expression<bool> _contains(Expression<String> column, String needle) {
    return FunctionCallExpression<int>(
      'instr',
      [column.lower(), Variable<String>(needle)],
    ).isBiggerThanValue(0);
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _validate(TransactionDraft draft) async {
    if (draft.amountMinor <= 0) {
      throw const ValidationException('Amount must be more than zero.');
    }
    if ((draft.note?.trim().length ?? 0) > 500) {
      throw const ValidationException('Note must be 500 characters or fewer.');
    }

    final account = await _accountById(draft.accountId);
    if (account == null) {
      throw const ValidationException('Choose an account.');
    }

    if (draft.type == TransactionType.transfer) {
      if (draft.categoryId != null) {
        throw const ValidationException('Transfers do not have a category.');
      }
      if (draft.toAccountId == null ||
          await _accountById(draft.toAccountId!) == null) {
        throw const ValidationException('Choose the account to transfer to.');
      }
      if (draft.toAccountId == draft.accountId) {
        throw const ValidationException(
          'Choose two different accounts for a transfer.',
        );
      }
      return;
    }

    if (draft.toAccountId != null) {
      throw const ValidationException(
        'Only transfers have a destination account.',
      );
    }
    final categoryId = draft.categoryId;
    final category = categoryId == null
        ? null
        : await (_db.select(_db.categories)
              ..where((c) => c.id.equals(categoryId)))
            .getSingleOrNull();
    if (category == null) {
      throw const ValidationException('Choose a category.');
    }
    final expectedKind = draft.type == TransactionType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    if (category.kind != expectedKind) {
      throw ValidationException(
        '"${category.name}" is not an ${expectedKind.name} category.',
      );
    }
  }

  Future<AccountRecord?> _accountById(int id) =>
      (_db.select(_db.accounts)..where((a) => a.id.equals(id)))
          .getSingleOrNull();
}
