import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/core/errors/validation_exception.dart';
import 'package:expense_tracker/core/widgets/gradient_button.dart';
import 'package:expense_tracker/features/categories/data/category_repository.dart';
import 'package:expense_tracker/features/categories/presentation/category_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the form to add a category of [kind], or to edit [existing].
Future<void> showCategoryForm(
  BuildContext context, {
  required CategoryKind kind,
  CategoryRecord? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Above the app shell, so the bottom bar never covers the sheet.
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => CategoryForm(kind: kind, existing: existing),
  );
}

class CategoryForm extends ConsumerStatefulWidget {
  const CategoryForm({super.key, required this.kind, this.existing});

  final CategoryKind kind;
  final CategoryRecord? existing;

  @override
  ConsumerState<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late String _iconKey = widget.existing?.iconKey ?? 'more';
  late int _color = widget.existing?.color ?? categoryColors.first;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final repository = ref.read(categoryRepositoryProvider);
    try {
      final existing = widget.existing;
      if (existing == null) {
        await repository.add(
          name: _name.text,
          kind: widget.kind,
          iconKey: _iconKey,
          color: _color,
        );
      } else {
        await repository.update(
          existing.id,
          name: _name.text,
          iconKey: _iconKey,
          color: _color,
        );
      }
      navigator.pop();
    } on ValidationException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kindLabel = widget.kind == CategoryKind.expense
        ? 'expense'
        : 'income';

    // Fields scroll; the save button stays pinned below them.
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
                  Text(
                    widget.existing == null
                        ? 'New $kindLabel category'
                        : 'Edit category',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      CategoryAvatar(
                        iconKey: _iconKey,
                        color: _color,
                        size: 56,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: TextField(
                          controller: _name,
                          autofocus: widget.existing == null,
                          maxLength: 40,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: 'Name',
                            counterText: '',
                            errorText: _error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Icon', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final MapEntry(key: key, value: icon)
                          in categoryIcons.entries)
                        IconButton(
                          tooltip: key,
                          isSelected: key == _iconKey,
                          onPressed: () => setState(() => _iconKey = key),
                          style: IconButton.styleFrom(
                            backgroundColor: key == _iconKey
                                ? colors.primaryContainer
                                : colors.surfaceContainer,
                          ),
                          icon: Icon(
                            icon,
                            color: key == _iconKey
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Color', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final value in categoryColors)
                        Semantics(
                          button: true,
                          selected: value == _color,
                          label: 'Color ${categoryColors.indexOf(value) + 1}',
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => setState(() => _color = value),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(value),
                                shape: BoxShape.circle,
                                border: value == _color
                                    ? Border.all(
                                        color: colors.onSurface,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              child: value == _color
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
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
              label: 'Save',
              expand: true,
              onPressed: _saving ? null : _save,
            ),
          ),
        ],
      ),
    );
  }
}
