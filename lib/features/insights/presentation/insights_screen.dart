import 'package:expense_tracker/core/widgets/empty_state.dart';
import 'package:expense_tracker/features/transactions/presentation/add_transaction_sheet.dart';
import 'package:material_ui/material_ui.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: SafeArea(
        top: false,
        child: EmptyState(
          icon: Icons.insights_outlined,
          title: 'Insights need some data',
          message:
              'Add a few transactions and your spending patterns will show up here.',
          actionLabel: 'Add transaction',
          onAction: () => showAddTransactionSheet(context),
        ),
      ),
    );
  }
}
