// Drift's check() constraints refer to the column's own getter. The code
// generator reads them at build time; the getters never run recursively.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// What a transaction does to money.
enum TransactionType { expense, income, transfer }

/// Which transactions a category can be used for.
enum CategoryKind { expense, income }

enum AccountType { cash, bank, card, wallet }

@DataClassName('CategoryRecord')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get kind => textEnum<CategoryKind>()();

  /// Key into the app's icon set, e.g. `restaurant`. Stored as a key rather
  /// than a code point so icon tree-shaking keeps working.
  TextColumn get iconKey => text()();

  /// ARGB color value.
  IntColumn get color => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
}

@DataClassName('AccountRecord')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get type => textEnum<AccountType>()();

  /// Balance before the first recorded transaction, in paise.
  IntColumn get openingBalanceMinor =>
      integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('TransactionRecord')
@TableIndex(name: 'idx_transactions_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'idx_transactions_category', columns: {#categoryId})
@TableIndex(name: 'idx_transactions_account', columns: {#accountId})
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<TransactionType>()();

  /// Always positive, in paise. [type] decides the direction.
  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerThanValue(0))();

  /// Account the money leaves (expense, transfer) or enters (income).
  IntColumn get accountId => integer().references(Accounts, #id)();

  /// Destination account. Only set for transfers.
  IntColumn get toAccountId =>
      integer().nullable().references(Accounts, #id)();

  /// Required for expenses and income, empty for transfers.
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().nullable().withLength(max: 500)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
        "CHECK ((type = 'transfer' AND to_account_id IS NOT NULL "
            'AND to_account_id <> account_id AND category_id IS NULL) '
            "OR (type <> 'transfer' AND to_account_id IS NULL "
            'AND category_id IS NOT NULL))',
      ];
}

/// A monthly spending limit for one category, or overall when
/// [categoryId] is null.
@DataClassName('BudgetRecord')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().nullable().unique().references(Categories, #id)();
  IntColumn get amountMinor =>
      integer().check(amountMinor.isBiggerThanValue(0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
