import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fresh in-memory database with the default data, closed after the test.
AppDatabase createTestDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// Looks up a seeded category by name.
Future<CategoryRecord> categoryNamed(AppDatabase db, String name) =>
    (db.select(db.categories)..where((c) => c.name.equals(name))).getSingle();

/// The seeded Cash account.
Future<AccountRecord> cashAccount(AppDatabase db) =>
    (db.select(db.accounts)..where((a) => a.name.equals('Cash'))).getSingle();
