import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/formatters.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onDismissed,
  });

  final Transaction transaction;
  final VoidCallback onDismissed;

  IconData get _categoryIcon => switch (transaction.category) {
        TransactionCategory.food => Icons.restaurant_outlined,
        TransactionCategory.transport => Icons.directions_bus_outlined,
        TransactionCategory.data => Icons.wifi_rounded,
        TransactionCategory.other => transaction.isIncome
            ? Icons.savings_outlined
            : Icons.receipt_long_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = transaction.isIncome;
    final amountColor =
        isIncome ? const Color(0xFF1B5E20) : theme.colorScheme.error;

    return Dismissible(
      key: ValueKey('transaction_${transaction.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: Colors.white),
          ],
        ),
      ),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: CircleAvatar(
            backgroundColor: isIncome
                ? const Color(0xFFC8E6C9)
                : theme.colorScheme.secondaryContainer,
            foregroundColor: isIncome
                ? const Color(0xFF1B5E20)
                : theme.colorScheme.onSecondaryContainer,
            child: Icon(_categoryIcon, size: 22),
          ),
          title: Text(
            transaction.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${transaction.category.label} • ${formatDate(transaction.date)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${isIncome ? '+' : '-'}${formatCurrency(transaction.amount)}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
