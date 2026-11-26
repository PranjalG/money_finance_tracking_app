import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:expense_tracker/core/database/default_data.dart';
import 'package:expense_tracker/core/database/tables.dart';

export 'package:expense_tracker/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, Accounts, Transactions, Budgets])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database. Native platforms use a SQLite file in the
  /// app's documents folder. Web uses SQLite compiled to WebAssembly, which
  /// needs `web/sqlite3.wasm` and `web/drift_worker.js`.
  factory AppDatabase.open() => AppDatabase(
        driftDatabase(
          name: 'expense_tracker',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await migrator.createAll();
          await insertDefaultData(this);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
