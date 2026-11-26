import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/database/database_provider.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(appDatabaseProvider)),
);

/// Categories are archived rather than deleted, so past transactions keep
/// their category.
class CategoryRepository {
  CategoryRepository(this._db);

  final AppDatabase _db;

  $CategoriesTable get _categories => _db.categories;

  Stream<List<CategoryRecord>> watchAll({
    CategoryKind? kind,
    bool includeArchived = false,
  }) {
    final query = _db.select(_categories)
      ..where(
        (c) => Expression.and([
          if (kind != null) c.kind.equalsValue(kind),
          if (!includeArchived) c.isArchived.equals(false),
        ]),
      )
      ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.id)]);
    return query.watch();
  }

  Future<CategoryRecord?> findById(int id) =>
      (_db.select(_categories)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  Future<int> add({
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required int color,
  }) async {
    final cleanName = _validName(name);
    final maxOrder = _categories.sortOrder.max();
    final last = await (_db.selectOnly(_categories)..addColumns([maxOrder]))
        .map((row) => row.read(maxOrder))
        .getSingle();

    return _db.into(_categories).insert(
          CategoriesCompanion.insert(
            name: cleanName,
            kind: kind,
            iconKey: iconKey,
            color: color,
            sortOrder: Value((last ?? -1) + 1),
          ),
        );
  }

  /// Changes name, icon or color. The kind is fixed once transactions may
  /// refer to the category.
  Future<void> update(
    int id, {
    String? name,
    String? iconKey,
    int? color,
  }) async {
    await (_db.update(_categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        name: name == null ? const Value.absent() : Value(_validName(name)),
        iconKey: Value.absentIfNull(iconKey),
        color: Value.absentIfNull(color),
      ),
    );
  }

  Future<void> setArchived(int id, {required bool archived}) async {
    await (_db.update(_categories)..where((c) => c.id.equals(id)))
        .write(CategoriesCompanion(isArchived: Value(archived)));
  }

  static String _validName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Category name is required.');
    }
    if (trimmed.length > 40) {
      throw const ValidationException(
        'Category name must be 40 characters or fewer.',
      );
    }
    return trimmed;
  }
}
