import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/features/categories/data/category_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active categories of one kind, or all kinds when the argument is null.
final categoriesProvider = StreamProvider.autoDispose
    .family<List<CategoryRecord>, CategoryKind?>(
  (ref, kind) => ref.watch(categoryRepositoryProvider).watchAll(kind: kind),
);
