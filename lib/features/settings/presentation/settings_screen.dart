import 'package:expense_tracker/app/routes.dart';
import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/core/widgets/section_card.dart';
import 'package:go_router/go_router.dart';
import 'package:expense_tracker/features/settings/application/theme_mode_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.sm,
          AppSpacing.pageMargin,
          AppSpacing.lg + bottomInset,
        ),
        children: [
          SectionCard(
            icon: Icons.palette_outlined,
            title: 'Appearance & theme',
            subtitle: 'Choose how the app looks',
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) => ref
                  .read(themeModeProvider.notifier)
                  .setThemeMode(selection.first),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SectionCard(
            icon: Icons.category_outlined,
            title: 'Categories',
            subtitle: 'Add, rename or archive categories',
            child: OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.categories),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Manage categories'),
            ),
          ),
        ],
      ),
    );
  }
}
