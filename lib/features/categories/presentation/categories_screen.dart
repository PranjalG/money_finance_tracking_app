import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/core/database/app_database.dart';
import 'package:expense_tracker/features/categories/application/category_providers.dart';
import 'package:expense_tracker/features/categories/data/category_repository.dart';
import 'package:expense_tracker/features/categories/presentation/category_form.dart';
import 'package:expense_tracker/features/categories/presentation/category_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _CategoryAction { edit, archive, restore }

/// Add, edit, archive and restore categories.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;

  Future<void> _onAction(_CategoryAction action, CategoryRecord category) async {
    final repository = ref.read(categoryRepositoryProvider);
    switch (action) {
      case _CategoryAction.edit:
        await showCategoryForm(context, kind: _kind, existing: category);
      case _CategoryAction.archive:
        await repository.setArchived(category.id, archived: true);
      case _CategoryAction.restore:
        await repository.setArchived(category.id, archived: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ref.watch(managedCategoriesProvider(_kind));
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            tooltip: 'Add category',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => showCategoryForm(context, kind: _kind),
          ),
        ],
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
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<CategoryKind>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: CategoryKind.expense,
                        label: Text('Expense'),
                      ),
                      ButtonSegment(
                        value: CategoryKind.income,
                        label: Text('Income'),
                      ),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (s) => setState(() => _kind = s.first),
                  ),
                ),
              ),
              Expanded(
                child: categories.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) =>
                      Center(child: Text('Could not load categories: $error')),
                  data: (list) {
                    final active = list.where((c) => !c.isArchived).toList();
                    final archived = list.where((c) => c.isArchived).toList();
                    return ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.sm,
                        AppSpacing.pageMargin,
                        AppSpacing.xl + bottomInset,
                      ),
                      children: [
                        for (final c in active)
                          _CategoryRow(category: c, onAction: _onAction),
                        if (archived.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.sm,
                            ),
                            child: Text(
                              'Archived',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          for (final c in archived)
                            _CategoryRow(category: c, onAction: _onAction),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.onAction});

  final CategoryRecord category;
  final Future<void> Function(_CategoryAction, CategoryRecord) onAction;

  @override
  Widget build(BuildContext context) {
    final archived = category.isArchived;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          enabled: true,
          leading: Opacity(
            opacity: archived ? 0.5 : 1,
            child: CategoryAvatar(
              iconKey: category.iconKey,
              color: category.color,
              size: 40,
            ),
          ),
          title: Text(category.name),
          onTap: archived ? null : () => onAction(_CategoryAction.edit, category),
          trailing: PopupMenuButton<_CategoryAction>(
            tooltip: 'Options for ${category.name}',
            onSelected: (action) => onAction(action, category),
            itemBuilder: (_) => archived
                ? const [
                    PopupMenuItem(
                      value: _CategoryAction.restore,
                      child: Text('Restore'),
                    ),
                  ]
                : const [
                    PopupMenuItem(
                      value: _CategoryAction.edit,
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: _CategoryAction.archive,
                      child: Text('Archive'),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}
