import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';

typedef _CategorySeed = (String name, String iconKey, int color);

const _expenseCategories = <_CategorySeed>[
  ('Food & Dining', 'restaurant', 0xFFF97316),
  ('Groceries', 'shopping_cart', 0xFF10B981),
  ('Shopping', 'shopping_bag', 0xFFEC4899),
  ('Transport', 'directions_car', 0xFF3B82F6),
  ('Travel', 'flight', 0xFF06B6D4),
  ('Bills & Utilities', 'receipt', 0xFFF59E0B),
  ('Entertainment', 'movie', 0xFF8B5CF6),
  ('Health', 'medical', 0xFFEF4444),
  ('Education', 'school', 0xFF6366F1),
  ('Other', 'more', 0xFF64748B),
];

const _incomeCategories = <_CategorySeed>[
  ('Salary', 'work', 0xFF10B981),
  ('Freelance', 'laptop', 0xFF0EA5E9),
  ('Investments', 'trending_up', 0xFF22C55E),
  ('Gifts', 'gift', 0xFFF472B6),
  ('Other income', 'more', 0xFF64748B),
];

/// Starter categories and a Cash account for a fresh database.
Future<void> insertDefaultData(AppDatabase db) async {
  await db.batch((batch) {
    var order = 0;
    for (final (kind, seeds) in [
      (CategoryKind.expense, _expenseCategories),
      (CategoryKind.income, _incomeCategories),
    ]) {
      for (final (name, iconKey, color) in seeds) {
        batch.insert(
          db.categories,
          CategoriesCompanion.insert(
            name: name,
            kind: kind,
            iconKey: iconKey,
            color: color,
            sortOrder: Value(order++),
          ),
        );
      }
    }
    batch.insert(
      db.accounts,
      AccountsCompanion.insert(name: 'Cash', type: AccountType.cash),
    );
  });
}
