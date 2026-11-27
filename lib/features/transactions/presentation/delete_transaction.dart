import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Deletes [transaction] and shows a snackbar that can undo it.
/// [onRestored] runs after an undo puts the transaction back.
Future<void> deleteTransactionWithUndo(
  BuildContext context,
  WidgetRef ref,
  TransactionDetails transaction, {
  VoidCallback? onRestored,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final repository = ref.read(transactionRepositoryProvider);
  final deleted = await repository.delete(transaction.record.id);
  if (deleted == null) return;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('"${transactionTitle(transaction)}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await repository.restore(deleted);
            onRestored?.call();
          },
        ),
      ),
    );
}
