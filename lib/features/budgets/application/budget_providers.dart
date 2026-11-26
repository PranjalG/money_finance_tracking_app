import 'package:expense_tracker/features/budgets/data/budget_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Budget progress for the month containing the given date. Pass the first
/// day of the month so equal months share one provider.
final budgetProgressProvider =
    StreamProvider.autoDispose.family<List<BudgetProgress>, DateTime>(
  (ref, month) => ref.watch(budgetRepositoryProvider).watchProgress(month),
);
