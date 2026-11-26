import 'package:expense_tracker/features/accounts/data/account_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active accounts with their current balances.
final accountBalancesProvider = StreamProvider.autoDispose<List<AccountBalance>>(
  (ref) => ref.watch(accountRepositoryProvider).watchBalances(),
);

/// Sum of all active account balances, in paise.
final totalBalanceProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(accountRepositoryProvider).watchTotalBalance(),
);
