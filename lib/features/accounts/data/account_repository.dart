import 'package:drift/drift.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/database/database_provider.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(appDatabaseProvider)),
);

class AccountBalance {
  const AccountBalance({required this.account, required this.balanceMinor});

  final AccountRecord account;
  final int balanceMinor;
}

/// Accounts are archived rather than deleted, so past transactions keep
/// their account.
class AccountRepository {
  AccountRepository(this._db);

  final AppDatabase _db;

  $AccountsTable get _accounts => _db.accounts;

  Stream<List<AccountRecord>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_accounts)
      ..where(
        (a) => includeArchived ? const Constant(true) : a.isArchived.equals(false),
      )
      ..orderBy([(a) => OrderingTerm.asc(a.sortOrder), (a) => OrderingTerm.asc(a.id)]);
    return query.watch();
  }

  /// Current balance of each account: opening balance, plus income, minus
  /// expenses and outgoing transfers, plus incoming transfers.
  Stream<List<AccountBalance>> watchBalances({bool includeArchived = false}) {
    return _db
        .customSelect(
          '''
SELECT a.*,
  a.opening_balance_minor
  + COALESCE((
      SELECT SUM(CASE WHEN t.type = 'income' THEN t.amount_minor
                      ELSE -t.amount_minor END)
      FROM transactions t WHERE t.account_id = a.id), 0)
  + COALESCE((
      SELECT SUM(t.amount_minor)
      FROM transactions t
      WHERE t.type = 'transfer' AND t.to_account_id = a.id), 0)
  AS balance
FROM accounts a
WHERE ?1 OR a.is_archived = 0
ORDER BY a.sort_order, a.id
''',
          variables: [Variable.withBool(includeArchived)],
          readsFrom: {_accounts, _db.transactions},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              AccountBalance(
                account: _accounts.map(row.data),
                balanceMinor: row.read<int>('balance'),
              ),
          ],
        );
  }

  /// Sum of all active account balances.
  Stream<int> watchTotalBalance() => watchBalances().map(
        (balances) => balances.fold(0, (sum, b) => sum + b.balanceMinor),
      );

  Future<int> add({
    required String name,
    required AccountType type,
    int openingBalanceMinor = 0,
  }) async {
    final maxOrder = _accounts.sortOrder.max();
    final last = await (_db.selectOnly(_accounts)..addColumns([maxOrder]))
        .map((row) => row.read(maxOrder))
        .getSingle();

    return _db.into(_accounts).insert(
          AccountsCompanion.insert(
            name: _validName(name),
            type: type,
            openingBalanceMinor: Value(openingBalanceMinor),
            sortOrder: Value((last ?? -1) + 1),
          ),
        );
  }

  Future<void> update(
    int id, {
    String? name,
    AccountType? type,
    int? openingBalanceMinor,
  }) async {
    await (_db.update(_accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        name: name == null ? const Value.absent() : Value(_validName(name)),
        type: Value.absentIfNull(type),
        openingBalanceMinor: Value.absentIfNull(openingBalanceMinor),
      ),
    );
  }

  Future<void> setArchived(int id, {required bool archived}) async {
    await (_db.update(_accounts)..where((a) => a.id.equals(id)))
        .write(AccountsCompanion(isArchived: Value(archived)));
  }

  static String _validName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Account name is required.');
    }
    if (trimmed.length > 40) {
      throw const ValidationException(
        'Account name must be 40 characters or fewer.',
      );
    }
    return trimmed;
  }
}
