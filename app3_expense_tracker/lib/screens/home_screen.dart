import 'package:material_ui/material_ui.dart';

import '../logic/expense_logic.dart';
import '../models/transaction.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Transaction> _transactions = _sampleTransactions();
  int _nextId = 6;

  TransactionType? _typeFilter;
  TransactionCategory? _categoryFilter;

  static List<Transaction> _sampleTransactions() {
    final now = DateTime.now();
    return [
      Transaction(
        id: 1,
        title: 'Holiday Allowance',
        amount: 50000,
        category: TransactionCategory.other,
        type: TransactionType.income,
        date: now.subtract(const Duration(days: 6)),
      ),
      Transaction(
        id: 2,
        title: 'Lunch at Cafeteria',
        amount: 3500,
        category: TransactionCategory.food,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 5)),
      ),
      Transaction(
        id: 3,
        title: 'Bus Fare',
        amount: 1200,
        category: TransactionCategory.transport,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 4)),
      ),
      Transaction(
        id: 4,
        title: 'Mobile Data Top-up',
        amount: 2000,
        category: TransactionCategory.data,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: 5,
        title: 'Groceries',
        amount: 7500,
        category: TransactionCategory.food,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  Future<void> _openAddTransaction() async {
    final result = await Navigator.of(context).push<Transaction>(
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(nextId: _nextId),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      _transactions.insert(0, result);
      _nextId++;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${result.title} added.')));
  }

  void _handleDismissed(Transaction transaction) {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return;

    setState(() => _transactions.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${transaction.title} deleted.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() {
                final insertAt = index > _transactions.length
                    ? _transactions.length
                    : index;
                _transactions.insert(insertAt, transaction);
              });
            },
          ),
        ),
      );
  }

  void _clearFilters() {
    setState(() {
      _typeFilter = null;
      _categoryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = summarizeTransactions(_transactions);
    final filtered = filterTransactions(
      _transactions,
      type: _typeFilter,
      category: _categoryFilter,
    )..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addTransactionFab'),
        onPressed: _openAddTransaction,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Transaction'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BalanceCard(summary: summary),
              const SizedBox(height: 16),
              _FilterBar(
                transactionCount: _transactions.length,
                filteredCount: filtered.length,
                typeFilter: _typeFilter,
                categoryFilter: _categoryFilter,
                onTypeChanged: (value) => setState(() => _typeFilter = value),
                onCategoryChanged: (value) =>
                    setState(() => _categoryFilter = value),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 32,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 42,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No transactions match your filters.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final transaction = filtered[index];
                    return TransactionTile(
                      transaction: transaction,
                      onDismissed: () => _handleDismissed(transaction),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary});

  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Remaining Balance',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatCurrency(summary.balance),
              key: const Key('balanceValue'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniSummary(
                  label: 'Income',
                  amount: summary.totalIncome,
                  icon: Icons.arrow_downward_rounded,
                  valueKey: const Key('incomeTotal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniSummary(
                  label: 'Expenses',
                  amount: summary.totalExpenses,
                  icon: Icons.arrow_upward_rounded,
                  valueKey: const Key('expenseTotal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSummary extends StatelessWidget {
  const _MiniSummary({
    required this.label,
    required this.amount,
    required this.icon,
    required this.valueKey,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCurrency(amount),
                    key: valueKey,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.transactionCount,
    required this.filteredCount,
    required this.typeFilter,
    required this.categoryFilter,
    required this.onTypeChanged,
    required this.onCategoryChanged,
  });

  final int transactionCount;
  final int filteredCount;
  final TransactionType? typeFilter;
  final TransactionCategory? categoryFilter;
  final ValueChanged<TransactionType?> onTypeChanged;
  final ValueChanged<TransactionCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Filters',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Showing $filteredCount of $transactionCount',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('typeFilter_all'),
                    label: const Text('All'),
                    selected: typeFilter == null,
                    onSelected: (_) => onTypeChanged(null),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: const Key('typeFilter_income'),
                    label: const Text('Income'),
                    selected: typeFilter == TransactionType.income,
                    onSelected: (_) => onTypeChanged(TransactionType.income),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: const Key('typeFilter_expense'),
                    label: const Text('Expense'),
                    selected: typeFilter == TransactionType.expense,
                    onSelected: (_) => onTypeChanged(TransactionType.expense),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  key: const Key('categoryFilter_all'),
                  label: const Text('All categories'),
                  selected: categoryFilter == null,
                  onSelected: (_) => onCategoryChanged(null),
                ),
                for (final category in TransactionCategory.values)
                  ChoiceChip(
                    key: ValueKey('categoryFilter_${category.name}'),
                    label: Text(category.label),
                    selected: categoryFilter == category,
                    onSelected: (_) => onCategoryChanged(category),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
