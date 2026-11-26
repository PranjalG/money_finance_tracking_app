import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/features/categories/data/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = CategoryRepository(db);
  });

  test('lists by kind in sort order, new categories last', () async {
    final id = await repo.add(
      name: 'Pets',
      kind: CategoryKind.expense,
      iconKey: 'pets',
      color: 0xFF84CC16,
    );

    final expense = await repo.watchAll(kind: CategoryKind.expense).first;
    expect(expense.first.name, 'Food & Dining');
    expect(expense.last.id, id);
    expect(expense.every((c) => c.kind == CategoryKind.expense), isTrue);

    final all = await repo.watchAll().first;
    expect(all, hasLength(16));
  });

  test('archived categories are hidden unless requested', () async {
    final groceries = await categoryNamed(db, 'Groceries');
    await repo.setArchived(groceries.id, archived: true);

    final active = await repo.watchAll(kind: CategoryKind.expense).first;
    expect(active.map((c) => c.name), isNot(contains('Groceries')));

    final everything = await repo
        .watchAll(kind: CategoryKind.expense, includeArchived: true)
        .first;
    expect(everything.map((c) => c.name), contains('Groceries'));
  });

  test('update changes only the given fields', () async {
    final groceries = await categoryNamed(db, 'Groceries');
    await repo.update(groceries.id, name: ' Supermarket ');

    final updated = (await repo.findById(groceries.id))!;
    expect(updated.name, 'Supermarket');
    expect(updated.iconKey, groceries.iconKey);
    expect(updated.color, groceries.color);
  });

  test('rejects empty names', () async {
    await expectLater(
      repo.add(
        name: ' ',
        kind: CategoryKind.income,
        iconKey: 'more',
        color: 0,
      ),
      throwsA(isA<ValidationException>()),
    );
  });
}
