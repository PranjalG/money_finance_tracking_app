import 'package:expense_tracker/core/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The single app database, opened on first use and closed with the app.
/// Tests override this with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});
