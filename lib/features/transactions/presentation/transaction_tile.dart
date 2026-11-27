import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/app/theme/app_typography.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/money/money.dart';
import 'package:expense_tracker/features/categories/presentation/category_icons.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Display text for a transaction: the note, else the category, else
/// "Transfer".
String transactionTitle(TransactionDetails t) {
  final note = t.record.note;
  if (note != null && note.isNotEmpty) return note;
  return t.category?.name ?? 'Transfer';
}

/// The signed, formatted amount and its color.
(String, Color) transactionAmount(BuildContext context, TransactionRecord r) {
  final palette = context.palette;
  return switch (r.type) {
    TransactionType.expense => (
        Money.format(-r.amountMinor),
        palette.expense,
      ),
    TransactionType.income => (
        Money.format(r.amountMinor, showSign: true),
        palette.income,
      ),
    TransactionType.transfer => (
        Money.format(r.amountMinor),
        Theme.of(context).colorScheme.onSurface,
      ),
  };
}

/// One row in a transaction list (DESIGN.md "Transaction List Items").
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final TransactionDetails transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final record = transaction.record;
    final category = transaction.category;
    final (amountText, amountColor) = transactionAmount(context, record);

    final accountLabel = record.type == TransactionType.transfer
        ? '${transaction.account.name} → ${transaction.toAccount?.name ?? ''}'
        : transaction.account.name;
    final time = DateFormat.jm().format(record.occurredAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              if (category != null)
                CategoryAvatar(iconKey: category.iconKey, color: category.color)
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primaryContainer,
                  ),
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transactionTitle(transaction),
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$accountLabel · $time',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amountText,
                    style: AppTypography.amountCard.copyWith(
                      color: amountColor,
                      fontSize: 17,
                    ),
                  ),
                  if (category != null && record.note != null)
                    Text(
                      category.name,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
