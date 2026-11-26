import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/database/database_provider.dart';
import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => BudgetRepository(ref.watch(appDatabaseProvider)),
);

enum BudgetStatus {
  /// Under 80% used.
  onTrack,

  /// 80% to 99% used.
  nearLimit,

  /// 100% or more used.
  over,
}

class BudgetProgress {
  const BudgetProgress({
    required this.budget,
    required this.spentMinor,
    this.category,
  });

  final BudgetRecord budget;

  /// Null for the overall budget.
  final CategoryRecord? category;
  final int spentMinor;

  int get remainingMinor => budget.amountMinor - spentMinor;

  /// Share of the budget used. Can exceed 1.
  double get fraction => spentMinor / budget.amountMinor;

  BudgetStatus get status {
    if (fraction >= 1) return BudgetStatus.over;
    if (fraction >= 0.8) return BudgetStatus.nearLimit;
    return BudgetStatus.onTrack;
  }
}

/// Monthly budgets: one overall limit and at most one per category.
class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;

  $BudgetsTable get _budgets => _db.budgets;

  /// Creates or replaces the budget for [categoryId], or the overall budget
  /// when [categoryId] is null.
  Future<void> setBudget({int? categoryId, required int amountMinor}) async {
    if (amountMinor <= 0) {
      throw const ValidationException('Budget must be more than zero.');
    }
    await _db.transaction(() async {
      if (categoryId != null) {
        final category = await (_db.select(_db.categories)
              ..where((c) => c.id.equals(categoryId)))
            .getSingleOrNull();
        if (category == null || category.kind != CategoryKind.expense) {
          throw const ValidationException(
            'Budgets can only be set for expense categories.',
          );
        }
      }

      final existing = await (_db.select(_budgets)
            ..where(
              (b) => categoryId == null
                  ? b.categoryId.isNull()
                  : b.categoryId.equals(categoryId),
            ))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_budgets).insert(
              BudgetsCompanion.insert(
                categoryId: Value(categoryId),
                amountMinor: amountMinor,
              ),
            );
      } else {
        await (_db.update(_budgets)..where((b) => b.id.equals(existing.id)))
            .write(BudgetsCompanion(amountMinor: Value(amountMinor)));
      }
    });
  }

  Future<void> remove(int id) async {
    await (_db.delete(_budgets)..where((b) => b.id.equals(id))).go();
  }

  /// Every budget with what was spent against it in the month containing
  /// [month]. The overall budget comes first.
  Stream<List<BudgetProgress>> watchProgress(DateTime month) {
    final range = monthRange(month);
    return _db
        .customSelect(
          '''
SELECT b.*,
  c.id AS "c.id", c.name AS "c.name", c.kind AS "c.kind",
  c.icon_key AS "c.icon_key", c.color AS "c.color",
  c.sort_order AS "c.sort_order", c.is_archived AS "c.is_archived",
  COALESCE((
    SELECT SUM(t.amount_minor) FROM transactions t
    WHERE t.type = 'expense'
      AND t.occurred_at >= ?1 AND t.occurred_at < ?2
      AND (b.category_id IS NULL OR t.category_id = b.category_id)
  ), 0) AS spent
FROM budgets b
LEFT JOIN categories c ON c.id = b.category_id
ORDER BY b.category_id IS NOT NULL, c.sort_order, b.id
''',
          variables: [
            Variable<DateTime>(range.from),
            Variable<DateTime>(range.to),
          ],
          readsFrom: {_budgets, _db.categories, _db.transactions},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              BudgetProgress(
                budget: _budgets.map(row.data),
                category: row.data['c.id'] == null
                    ? null
                    : _db.categories.map(row.data, tablePrefix: 'c'),
                spentMinor: row.read<int>('spent'),
              ),
          ],
        );
  }
}
