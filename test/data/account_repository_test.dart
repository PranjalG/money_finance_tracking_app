import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/features/accounts/data/account_repository.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late AccountRepository accounts;
  late TransactionRepository transactions;

  setUp(() {
    db = createTestDatabase();
    accounts = AccountRepository(db);
    transactions = TransactionRepository(db);
  });

  test('balances include opening balance, income, expenses and transfers',
      () async {
    final cashId = (await cashAccount(db)).id;
    final bankId = await accounts.add(
      name: 'Bank',
      type: AccountType.bank,
      openingBalanceMinor: 1000000,
    );
    final groceries = (await categoryNamed(db, 'Groceries')).id;
    final salary = (await categoryNamed(db, 'Salary')).id;
    final day = DateTime(2026, 11, 1);

    await transactions.add(TransactionDraft(
      type: TransactionType.income,
      amountMinor: 500000,
      accountId: bankId,
      categoryId: salary,
      occurredAt: day,
    ));
    await transactions.add(TransactionDraft(
      type: TransactionType.transfer,
      amountMinor: 200000,
      accountId: bankId,
      toAccountId: cashId,
      occurredAt: day,
    ));
    await transactions.add(TransactionDraft(
      type: TransactionType.expense,
      amountMinor: 30000,
      accountId: cashId,
      categoryId: groceries,
      occurredAt: day,
    ));

    final balances = await accounts.watchBalances().first;
    expect(
      balances.map((b) => (b.account.name, b.balanceMinor)),
      [('Cash', 170000), ('Bank', 1300000)],
    );
    // Transfers move money between accounts without changing the total.
    expect(await accounts.watchTotalBalance().first, 1470000);
  });

  test('archived accounts are hidden from lists and totals', () async {
    final id = await accounts.add(
      name: 'Old wallet',
      type: AccountType.wallet,
      openingBalanceMinor: 5000,
    );
    await accounts.setArchived(id, archived: true);

    expect((await accounts.watchAll().first).map((a) => a.name), ['Cash']);
    expect(await accounts.watchTotalBalance().first, 0);
    expect(
      (await accounts.watchBalances(includeArchived: true).first).length,
      2,
    );
  });

  test('names are trimmed and validated', () async {
    final id = await accounts.add(name: '  Card  ', type: AccountType.card);
    expect((await accounts.watchAll().first).last.name, 'Card');

    await expectLater(
      accounts.add(name: '   ', type: AccountType.card),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      accounts.update(id, name: 'x' * 41),
      throwsA(isA<ValidationException>()),
    );
  });
}
