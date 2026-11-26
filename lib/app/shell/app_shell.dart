import 'package:expense_tracker/app/shell/add_button.dart';
import 'package:expense_tracker/app/shell/app_bottom_bar.dart';
import 'package:expense_tracker/app/shell/app_destinations.dart';
import 'package:expense_tracker/core/layout/window_size.dart';
import 'package:expense_tracker/core/widgets/gradient_button.dart';
import 'package:expense_tracker/features/transactions/presentation/add_transaction_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Top-level layout around the four tabs.
///
/// Phones get a bottom bar with a centre add button. Wider windows get a
/// navigation rail, extended with labels on desktop.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelected(int index) {
    // Tapping the current tab again returns it to its first page.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _onAdd(BuildContext context) => showAddTransactionSheet(context);

  @override
  Widget build(BuildContext context) {
    final windowSize = WindowSize.of(context);

    if (windowSize == WindowSize.compact) {
      return Scaffold(
        extendBody: true,
        body: navigationShell,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: AddButton(onPressed: () => _onAdd(context)),
        bottomNavigationBar: AppBottomBar(
          selectedIndex: navigationShell.currentIndex,
          onSelected: _onSelected,
        ),
      );
    }

    final extended = windowSize == WindowSize.expanded;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: extended,
              minExtendedWidth: 280,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelected,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: extended
                    ? GradientButton(
                        label: 'Add transaction',
                        icon: Icons.add_rounded,
                        onPressed: () => _onAdd(context),
                      )
                    : AddButton(size: 56, onPressed: () => _onAdd(context)),
              ),
              destinations: [
                for (final destination in appDestinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
            const VerticalDivider(),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
  }
}
