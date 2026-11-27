import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/dates/date_labels.dart';
import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:expense_tracker/core/money/money.dart';
import 'package:expense_tracker/core/widgets/empty_state.dart';
import 'package:expense_tracker/features/transactions/application/transaction_providers.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/presentation/delete_transaction.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_form.dart';
import 'package:expense_tracker/features/transactions/presentation/transaction_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum _Period { allTime, thisMonth, lastMonth }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  TransactionType? _type;
  _Period _period = _Period.allTime;

  /// Rows swiped away but not yet gone from the stream. Hiding them at once
  /// keeps the swipe animation from snapping back.
  final _hidden = <int>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  DateRange? _range(DateTime now) => switch (_period) {
    _Period.allTime => null,
    _Period.thisMonth => monthRange(now),
    _Period.lastMonth => monthRange(DateTime(now.year, now.month - 1)),
  };

  String _periodLabel(_Period period, DateTime now) => switch (period) {
    _Period.allTime => 'All time',
    _Period.thisMonth => DateFormat('MMM y').format(now),
    _Period.lastMonth => DateFormat(
      'MMM y',
    ).format(DateTime(now.year, now.month - 1)),
  };

  bool get _isFiltered =>
      _type != null ||
      _period != _Period.allTime ||
      _search.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final range = _range(now);
    final filter = TransactionFilter(
      from: range?.from,
      to: range?.to,
      type: _type,
      search: _search.text.trim().isEmpty ? null : _search.text.trim(),
    );
    final transactions = ref.watch(transactionsProvider(filter));
    final visible = transactions.value
        ?.where((t) => !_hidden.contains(t.record.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Transactions'),
            if (visible != null && visible.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              _CountBadge(count: visible.length),
            ],
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  0,
                  AppSpacing.pageMargin,
                  AppSpacing.sm,
                ),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search notes or categories',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  children: [
                    for (final (type, label) in [
                      (null, 'All'),
                      (TransactionType.expense, 'Expense'),
                      (TransactionType.income, 'Income'),
                      (TransactionType.transfer, 'Transfers'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          showCheckmark: false,
                          label: Text(label),
                          selected: _type == type,
                          onSelected: (_) => setState(() => _type = type),
                        ),
                      ),
                    PopupMenuButton<_Period>(
                      tooltip: 'Choose period',
                      initialValue: _period,
                      onSelected: (period) => setState(() => _period = period),
                      itemBuilder: (_) => [
                        for (final period in _Period.values)
                          PopupMenuItem(
                            value: period,
                            child: Text(_periodLabel(period, now)),
                          ),
                      ],
                      child: Chip(
                        avatar: const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                        ),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_periodLabel(_period, now)),
                            const Icon(Icons.arrow_drop_down_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: transactions.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text('Could not load transactions: $error'),
                  ),
                  data: (_) {
                    if (visible!.isEmpty) {
                      return _isFiltered
                          ? const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No matching transactions',
                              message: 'Try another search, type or period.',
                            )
                          : EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'No transactions yet',
                              message: 'Transactions you add will show up here, grouped by date.',
                              actionLabel: 'Add transaction',
                              onAction: () => showTransactionForm(context),
                            );
                    }
                    return _GroupedList(
                      transactions: visible,
                      onTap: (t) => showTransactionForm(context, existing: t),
                      onDismissed: (t) {
                        setState(() => _hidden.add(t.record.id));
                        deleteTransactionWithUndo(
                          context,
                          ref,
                          t,
                          onRestored: () {
                            if (mounted) {
                              setState(() => _hidden.remove(t.record.id));
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '$count total',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: colors.onPrimaryContainer),
      ),
    );
  }
}

/// Transactions grouped under one header per day, newest day first.
class _GroupedList extends StatelessWidget {
  const _GroupedList({
    required this.transactions,
    required this.onTap,
    required this.onDismissed,
  });

  final List<TransactionDetails> transactions;
  final ValueChanged<TransactionDetails> onTap;
  final ValueChanged<TransactionDetails> onDismissed;

  @override
  Widget build(BuildContext context) {
    final days = <DateTime, List<TransactionDetails>>{};
    for (final t in transactions) {
      days.putIfAbsent(dateOnly(t.record.occurredAt), () => []).add(t);
    }

    final children = <Widget>[];
    for (final MapEntry(key: day, value: items) in days.entries) {
      children.add(_DayHeader(day: day, transactions: items));
      for (final t in items) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Dismissible(
              key: ValueKey(t.record.id),
              direction: DismissDirection.endToStart,
              background: const _DeleteBackground(),
              onDismissed: (_) => onDismissed(t),
              child: TransactionTile(transaction: t, onTap: () => onTap(t)),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.sm,
        AppSpacing.pageMargin,
        AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
      ),
      children: children,
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.transactions});

  final DateTime day;
  final List<TransactionDetails> transactions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    var net = 0;
    for (final t in transactions) {
      switch (t.record.type) {
        case TransactionType.income:
          net += t.record.amountMinor;
        case TransactionType.expense:
          net -= t.record.amountMinor;
        case TransactionType.transfer:
          break;
      }
    }
    final netColor = net < 0
        ? palette.expense
        : net > 0
        ? palette.income
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(dayTitle(day), style: theme.textTheme.headlineSmall),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              daySubtitle(day),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (net != 0)
            Text(
              Money.format(net, showSign: true),
              style: theme.textTheme.labelLarge?.copyWith(color: netColor),
            ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Delete',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colors.onError),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.delete_outline_rounded, color: colors.onError),
        ],
      ),
    );
  }
}
