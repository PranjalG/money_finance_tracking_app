import 'package:expense_tracker/core/database/app_database.dart';

/// Values for creating or editing a transaction.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amountMinor,
    required this.accountId,
    required this.occurredAt,
    this.categoryId,
    this.toAccountId,
    this.note,
  });

  final TransactionType type;
  final int amountMinor;
  final int accountId;
  final DateTime occurredAt;

  /// Required for expenses and income.
  final int? categoryId;

  /// Required for transfers.
  final int? toAccountId;
  final String? note;
}

/// A transaction with its account and category resolved.
class TransactionDetails {
  const TransactionDetails({
    required this.record,
    required this.account,
    this.toAccount,
    this.category,
  });

  final TransactionRecord record;
  final AccountRecord account;
  final AccountRecord? toAccount;
  final CategoryRecord? category;
}

/// Which transactions to list. All fields are optional; null means "any".
class TransactionFilter {
  const TransactionFilter({
    this.from,
    this.to,
    this.type,
    this.categoryId,
    this.accountId,
    this.search,
    this.limit,
  });

  /// Inclusive start.
  final DateTime? from;

  /// Exclusive end.
  final DateTime? to;
  final TransactionType? type;
  final int? categoryId;

  /// Matches transactions from or to this account.
  final int? accountId;

  /// Case-insensitive text matched against the note and category name.
  final String? search;
  final int? limit;

  @override
  bool operator ==(Object other) =>
      other is TransactionFilter &&
      other.from == from &&
      other.to == to &&
      other.type == type &&
      other.categoryId == categoryId &&
      other.accountId == accountId &&
      other.search == search &&
      other.limit == limit;

  @override
  int get hashCode =>
      Object.hash(from, to, type, categoryId, accountId, search, limit);
}

/// Income and expense totals for a period. Transfers are excluded because
/// they move money without changing the total.
class PeriodTotals {
  const PeriodTotals({this.incomeMinor = 0, this.expenseMinor = 0});

  final int incomeMinor;
  final int expenseMinor;

  int get netMinor => incomeMinor - expenseMinor;

  @override
  bool operator ==(Object other) =>
      other is PeriodTotals &&
      other.incomeMinor == incomeMinor &&
      other.expenseMinor == expenseMinor;

  @override
  int get hashCode => Object.hash(incomeMinor, expenseMinor);

  @override
  String toString() =>
      'PeriodTotals(income: $incomeMinor, expense: $expenseMinor)';
}

class DailyTotals {
  const DailyTotals({required this.date, required this.totals});

  /// Local midnight of the day.
  final DateTime date;
  final PeriodTotals totals;
}

class CategoryTotal {
  const CategoryTotal({required this.category, required this.totalMinor});

  final CategoryRecord category;
  final int totalMinor;
}
