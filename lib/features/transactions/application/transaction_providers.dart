import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Transactions matching a filter, newest first.
final transactionsProvider = StreamProvider.autoDispose
    .family<List<TransactionDetails>, TransactionFilter>(
  (ref, filter) => ref.watch(transactionRepositoryProvider).watch(filter),
);

/// Income and expense totals for a period.
final periodTotalsProvider =
    StreamProvider.autoDispose.family<PeriodTotals, DateRange>(
  (ref, range) => ref.watch(transactionRepositoryProvider).watchTotals(range),
);

/// Per-day totals for a period, for charts.
final dailyTotalsProvider =
    StreamProvider.autoDispose.family<List<DailyTotals>, DateRange>(
  (ref, range) =>
      ref.watch(transactionRepositoryProvider).watchDailyTotals(range),
);

/// Spending per category for a period, largest first.
final categorySpendingProvider =
    StreamProvider.autoDispose.family<List<CategoryTotal>, DateRange>(
  (ref, range) =>
      ref.watch(transactionRepositoryProvider).watchCategoryTotals(range),
);
