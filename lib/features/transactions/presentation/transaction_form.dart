import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/app/theme/app_typography.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/dates/date_labels.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/core/money/money.dart';
import 'package:expense_tracker/core/widgets/gradient_button.dart';
import 'package:expense_tracker/features/accounts/application/account_providers.dart';
import 'package:expense_tracker/features/categories/application/category_providers.dart';
import 'package:expense_tracker/features/categories/presentation/category_icons.dart';
import 'package:expense_tracker/features/transactions/data/transaction_models.dart';
import 'package:expense_tracker/features/transactions/data/transaction_repository.dart';
import 'package:expense_tracker/features/transactions/presentation/delete_transaction.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the form to add a transaction, or to edit [existing].
Future<void> showTransactionForm(
  BuildContext context, {
  TransactionDetails? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Above the app shell, so the bottom bar never covers the sheet.
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => TransactionForm(existing: existing),
  );
}

class TransactionForm extends ConsumerStatefulWidget {
  const TransactionForm({super.key, this.existing});

  final TransactionDetails? existing;

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late TransactionType _type;
  late DateTime _occurredAt;
  int? _categoryId;
  int? _accountId;
  int? _toAccountId;
  String? _amountError;
  String? _formError;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;
  bool get _isTransfer => _type == TransactionType.transfer;

  @override
  void initState() {
    super.initState();
    final record = widget.existing?.record;
    _type = record?.type ?? TransactionType.expense;
    _occurredAt = record?.occurredAt ?? DateTime.now();
    _categoryId = record?.categoryId;
    _accountId = record?.accountId;
    _toAccountId = record?.toAccountId;
    _note.text = record?.note ?? '';
    if (record != null) _amount.text = _editableAmount(record.amountMinor);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  static String _editableAmount(int minor) =>
      minor % 100 == 0 ? '${minor ~/ 100}' : (minor / 100).toStringAsFixed(2);

  void _setType(TransactionType type) {
    setState(() {
      // A category only fits one kind, so switching kinds clears it.
      if (_kindOf(type) != _kindOf(_type)) _categoryId = null;
      _type = type;
      _formError = null;
    });
  }

  static CategoryKind? _kindOf(TransactionType type) => switch (type) {
    TransactionType.expense => CategoryKind.expense,
    TransactionType.income => CategoryKind.income,
    TransactionType.transfer => null,
  };

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _occurredAt.hour,
        time?.minute ?? _occurredAt.minute,
      );
    });
  }

  Future<void> _save(int accountId) async {
    final amount = Money.parse(_amount.text);
    if (amount == null || amount == 0) {
      setState(() => _amountError = 'Enter an amount');
      return;
    }
    if (!_isTransfer && _categoryId == null) {
      setState(() {
        _amountError = null;
        _formError = 'Choose a category';
      });
      return;
    }

    final draft = TransactionDraft(
      type: _type,
      amountMinor: amount,
      accountId: accountId,
      toAccountId: _isTransfer ? _toAccountId : null,
      categoryId: _isTransfer ? null : _categoryId,
      occurredAt: _occurredAt,
      note: _note.text,
    );

    setState(() {
      _saving = true;
      _amountError = null;
      _formError = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(transactionRepositoryProvider);
    try {
      if (_isEditing) {
        await repository.update(widget.existing!.record.id, draft);
      } else {
        await repository.add(draft);
      }
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'Transaction updated' : 'Transaction added',
            ),
          ),
        );
    } on ValidationException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _formError = error.message;
        });
      }
    }
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    await deleteTransactionWithUndo(context, ref, widget.existing!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accounts = ref.watch(accountBalancesProvider).value ?? const [];
    final accountId =
        _accountId ?? (accounts.isEmpty ? null : accounts.first.account.id);

    // Fields scroll; the save button stays pinned below them so it is always
    // reachable on short screens and above the keyboard.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEditing ? 'Edit transaction' : 'Add transaction',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                      if (_isEditing)
                        IconButton(
                          tooltip: 'Delete transaction',
                          onPressed: _saving ? null : _delete,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: colors.error,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<TransactionType>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: TransactionType.expense,
                        label: Text('Expense'),
                      ),
                      ButtonSegment(
                        value: TransactionType.income,
                        label: Text('Income'),
                      ),
                      ButtonSegment(
                        value: TransactionType.transfer,
                        label: Text('Transfer'),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (selection) =>
                        _setType(selection.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _amount,
                    autofocus: !_isEditing,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: AppTypography.amountDisplay.copyWith(
                      color: colors.onSurface,
                      fontSize: 32,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '${Money.symbol} ',
                      prefixStyle: AppTypography.amountDisplay.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 32,
                      ),
                      hintText: '0',
                      errorText: _amountError,
                    ),
                    onChanged: (_) {
                      if (_amountError != null) {
                        setState(() => _amountError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (!_isTransfer) ...[
                    Text('Category', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    _CategoryPicker(
                      kind: _kindOf(_type)!,
                      selectedId: _categoryId,
                      onSelected: (id) => setState(() {
                        _categoryId = id;
                        _formError = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  DropdownButtonFormField<int>(
                    key: ValueKey(('from', accountId, accounts.length)),
                    initialValue: accountId,
                    decoration: InputDecoration(
                      labelText: _isTransfer ? 'From account' : 'Account',
                    ),
                    items: [
                      for (final a in accounts)
                        DropdownMenuItem(
                          value: a.account.id,
                          child: Text(a.account.name),
                        ),
                    ],
                    onChanged: (id) => setState(() => _accountId = id),
                  ),
                  if (_isTransfer) ...[
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<int>(
                      key: ValueKey(('to', _toAccountId, accounts.length)),
                      initialValue: _toAccountId,
                      decoration: const InputDecoration(
                        labelText: 'To account',
                      ),
                      items: [
                        for (final a in accounts)
                          if (a.account.id != accountId)
                            DropdownMenuItem(
                              value: a.account.id,
                              child: Text(a.account.name),
                            ),
                      ],
                      onChanged: (id) => setState(() => _toAccountId = id),
                    ),
                    if (accounts.length < 2)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          'Add a second account to make transfers.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _pickDateTime,
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(dateTimeLabel(_occurredAt)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _note,
                    maxLength: 500,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'e.g. Blue Tokai coffee',
                      counterText: '',
                    ),
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _formError!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: GradientButton(
              label: _isEditing ? 'Save changes' : 'Save',
              expand: true,
              onPressed: _saving || accountId == null
                  ? null
                  : () => _save(accountId),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker({
    required this.kind,
    required this.selectedId,
    required this.onSelected,
  });

  final CategoryKind kind;
  final int? selectedId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider(kind));
    return categories.when(
      loading: () => const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Text('Could not load categories: $error'),
      data: (list) => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final category in list)
            ChoiceChip(
              showCheckmark: false,
              avatar: Icon(
                categoryIcon(category.iconKey),
                color: Color(category.color),
                size: 18,
              ),
              label: Text(category.name),
              selected: category.id == selectedId,
              onSelected: (_) => onSelected(category.id),
            ),
        ],
      ),
    );
  }
}
