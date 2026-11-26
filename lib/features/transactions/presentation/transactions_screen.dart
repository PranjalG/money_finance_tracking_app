import 'package:expense_tracker/core/widgets/empty_state.dart';
import 'package:expense_tracker/features/transactions/presentation/add_transaction_sheet.dart';
import 'package:material_ui/material_ui.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: SafeArea(
        top: false,
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No transactions yet',
          message: 'Transactions you add will show up here, grouped by date.',
          actionLabel: 'Add transaction',
          onAction: () => showAddTransactionSheet(context),
        ),
      ),
    );
  }
}
