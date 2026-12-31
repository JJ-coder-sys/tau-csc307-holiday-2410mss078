import 'package:material_ui/material_ui.dart';

import '../logic/expense_logic.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/category_style.dart';
import '../utils/formatters.dart';
import '../widgets/budget_card.dart';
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
  int _tabIndex = 0;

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

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Map<TransactionCategory, double> _spentByCategory() {
    final totals = <TransactionCategory, double>{};
    for (final transaction in _transactions) {
      if (transaction.isExpense) {
        totals[transaction.category] =
            (totals[transaction.category] ?? 0) + transaction.amount;
      }
    }
    return totals;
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
    final hadFilters = _typeFilter != null || _categoryFilter != null;
    setState(() {
      _typeFilter = null;
      _categoryFilter = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            hadFilters ? 'Filters cleared.' : 'No filters are active.',
          ),
        ),
      );
  }

  void _applyCategoryFilter(TransactionCategory category) {
    setState(() {
      _tabIndex = 0;
      _typeFilter = null;
      _categoryFilter = category;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${category.label} filter applied.')),
      );
  }

  void _showBalancesSheet(ExpenseSummary summary) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: ExpenseColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ExpenseColors.line,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ExpenseColors.teal.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: ExpenseColors.tealDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Balance breakdown',
                        style: TextStyle(
                          color: ExpenseColors.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('closeBalancesSheet'),
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: ExpenseColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _BalanceSheetRow(
                  label: 'Total Balance',
                  amount: formatCurrency(summary.balance),
                  color: ExpenseColors.navy,
                ),
                const SizedBox(height: 10),
                _BalanceSheetRow(
                  label: 'Income',
                  amount: '+${formatCurrency(summary.totalIncome)}',
                  color: ExpenseColors.green,
                ),
                const SizedBox(height: 10),
                _BalanceSheetRow(
                  label: 'Expenses',
                  amount: '-${formatCurrency(summary.totalExpenses)}',
                  color: ExpenseColors.red,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const Key('openInsightsButton'),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    setState(() => _tabIndex = 2);
                  },
                  icon: const Icon(Icons.pie_chart_outline_rounded, size: 19),
                  label: const Text('Open spending insights'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCategorySheet(TransactionCategory category) {
    final spent = _spentByCategory()[category] ?? 0;
    final budget = category.weeklyBudget;
    final left = budget - spent;
    final items =
        _transactions
            .where((transaction) => transaction.category == category)
            .toList()
          ..sort((a, b) {
            final byDate = b.date.compareTo(a.date);
            return byDate != 0 ? byDate : b.id.compareTo(a.id);
          });
    final color = category.color;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: ExpenseColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.78,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ExpenseColors.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(category.icon, color: color, size: 21),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          '${category.label} spending',
                          style: const TextStyle(
                            color: ExpenseColors.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('closeCategorySheet'),
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: ExpenseColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _CategoryStat(
                          label: 'Spent',
                          value: formatCurrency(spent),
                          valueKey: const Key('categorySheetSpent'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryStat(
                          label: 'Weekly budget',
                          value: formatCurrency(budget),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryStat(
                          label: left >= 0 ? 'Left' : 'Over',
                          value: formatCurrency(left >= 0 ? left : -left),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Transactions (${items.length})',
                    style: const TextStyle(
                      color: ExpenseColors.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ExpenseColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ExpenseColors.line),
                      ),
                      child: Text(
                        'No ${category.label.toLowerCase()} transactions yet.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ExpenseColors.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    )
                  else
                    for (final item in items)
                      _CategorySheetItem(transaction: item, color: color),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('categorySheetFilterButton'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _applyCategoryFilter(category);
                    },
                    icon: const Icon(Icons.filter_list_rounded, size: 19),
                    label: const Text('View in transactions'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showInfoSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: ExpenseColors.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ExpenseColors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: ExpenseColors.teal.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: ExpenseColors.tealDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'About Expense Tracker',
                      style: TextStyle(
                        color: ExpenseColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'A Flutter personal finance app for tracking daily income and '
                'expenses, filtering transactions, and keeping spending within '
                'weekly category budgets.',
                style: TextStyle(
                  color: ExpenseColors.muted,
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              const _InfoRow(
                icon: Icons.add_circle_outline_rounded,
                text: 'Add income and expense transactions with a date picker',
              ),
              const _InfoRow(
                icon: Icons.filter_list_rounded,
                text:
                    'Filter by type or category, and swipe to delete with Undo',
              ),
              const _InfoRow(
                icon: Icons.pie_chart_outline_rounded,
                text: 'See top spending categories and budget progress at a glance',
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = summarizeTransactions(_transactions);
    final filtered =
        filterTransactions(
          _transactions,
          type: _typeFilter,
          category: _categoryFilter,
        )..sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          return byDate != 0 ? byDate : b.id.compareTo(a.id);
        });
    final spentByCategory = _spentByCategory();

    return Scaffold(
      backgroundColor: ExpenseColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _DashboardHeader(
              greeting: _greeting,
              onClearFilters: _clearFilters,
              onAddTransaction: _openAddTransaction,
              onInfo: _showInfoSheet,
            ),
            Expanded(
              child: IndexedStack(
                index: _tabIndex,
                children: [
                  _buildHomeTab(summary, filtered, spentByCategory),
                  _buildBudgetTab(spentByCategory),
                  _buildActivityTab(spentByCategory),
                  _buildMenuTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() => _tabIndex = index),
      ),
    );
  }

  Widget _buildHomeTab(
    ExpenseSummary summary,
    List<Transaction> filtered,
    Map<TransactionCategory, double> spentByCategory,
  ) {
    return SingleChildScrollView(
      key: const PageStorageKey('homeTab'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BalanceHero(
            balance: summary.balance,
            onBalancesTap: () => _showBalancesSheet(summary),
          ),
          const SizedBox(height: 14),
          _IncomeExpenseCard(summary: summary),
          const SizedBox(height: 20),
          const _SectionHeader(title: 'Top 5 expenses', pillText: 'This week'),
          const SizedBox(height: 12),
          _TopExpenses(
            transactions: _transactions,
            onCategoryTap: _showCategorySheet,
          ),
          const SizedBox(height: 20),
          const _SectionHeader(title: 'Spend vs budget', pillText: 'This week'),
          const SizedBox(height: 12),
          BudgetGrid(
            spentByCategory: spentByCategory,
            keyPrefix: 'homeBudget',
            onCategoryTap: _showCategorySheet,
          ),
          const SizedBox(height: 24),
          _SectionHeader(
            title: 'Transactions',
            pillText: 'Showing ${filtered.length} of ${_transactions.length}',
          ),
          const SizedBox(height: 12),
          _FilterBar(
            typeFilter: _typeFilter,
            categoryFilter: _categoryFilter,
            onTypeChanged: (value) => setState(() => _typeFilter = value),
            onCategoryChanged: (value) =>
                setState(() => _categoryFilter = value),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            _EmptyState(onClear: _clearFilters)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final transaction in filtered)
                  TransactionTile(
                    transaction: transaction,
                    onDismissed: () => _handleDismissed(transaction),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildBudgetTab(Map<TransactionCategory, double> spentByCategory) {
    var totalBudget = 0.0;
    var totalSpent = 0.0;
    for (final category in TransactionCategory.values) {
      totalBudget += category.weeklyBudget;
      totalSpent += spentByCategory[category] ?? 0;
    }
    final remaining = totalBudget - totalSpent;

    return SingleChildScrollView(
      key: const PageStorageKey('budgetTab'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Budget Planner',
            style: TextStyle(
              color: ExpenseColors.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Weekly limits by category. Spending updates automatically.',
            style: TextStyle(
              color: ExpenseColors.muted,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: ExpenseColors.navy,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: ExpenseColors.navy.withValues(alpha: 0.2),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total weekly budget',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCurrency(totalBudget),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Spent ${formatCurrency(totalSpent)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      remaining >= 0
                          ? '${formatCurrency(remaining)} left'
                          : '${formatCurrency(-remaining)} over',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          BudgetGrid(
            spentByCategory: spentByCategory,
            keyPrefix: 'budgetTab',
            onCategoryTap: _showCategorySheet,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ExpenseColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ExpenseColors.line),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: ExpenseColors.tealDark,
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Budgets are sample weekly limits for Food, Transport, Data '
                    'and Other. Add or delete transactions to watch them update.',
                    style: TextStyle(
                      color: ExpenseColors.muted,
                      fontSize: 11.5,
                      height: 1.45,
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

  Widget _buildActivityTab(Map<TransactionCategory, double> spentByCategory) {
    final summary = summarizeTransactions(_transactions);
    final totalExpenses = summary.totalExpenses;
    return SingleChildScrollView(
      key: const PageStorageKey('activityTab'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Spending Insights',
            style: TextStyle(
              color: ExpenseColors.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'A quick breakdown of where your money goes this week.',
            style: TextStyle(
              color: ExpenseColors.muted,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: ExpenseColors.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ExpenseColors.line),
              boxShadow: [
                BoxShadow(
                  color: ExpenseColors.navy.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total spent this week',
                  style: TextStyle(
                    color: ExpenseColors.muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatCurrency(totalExpenses),
                  style: const TextStyle(
                    color: ExpenseColors.ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 14),
                for (final category in TransactionCategory.values) ...[
                  _CategoryBreakdownRow(
                    key: ValueKey('activityCategory_${category.name}'),
                    category: category,
                    spent: spentByCategory[category] ?? 0,
                    total: totalExpenses,
                    onTap: () => _showCategorySheet(category),
                  ),
                  if (category != TransactionCategory.values.last)
                    const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    return SingleChildScrollView(
      key: const PageStorageKey('menuTab'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Menu & About',
            style: TextStyle(
              color: ExpenseColors.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ExpenseColors.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ExpenseColors.line),
              boxShadow: [
                BoxShadow(
                  color: ExpenseColors.navy.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: ExpenseColors.teal.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: ExpenseColors.tealDark,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Personal Expense & Budget Tracker',
                  style: TextStyle(
                    color: ExpenseColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Stay on top of your daily spending with simple summaries, '
                  'filters, swipe-to-delete and weekly category budgets.',
                  style: TextStyle(
                    color: ExpenseColors.muted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                const _MenuFeatureRow(
                  icon: Icons.summarize_outlined,
                  text: 'Balance, income and expense summary',
                ),
                const _MenuFeatureRow(
                  icon: Icons.filter_list_rounded,
                  text: 'Type and category filters',
                ),
                const _MenuFeatureRow(
                  icon: Icons.swipe_left_alt_rounded,
                  text: 'Swipe to delete with Undo',
                ),
                const _MenuFeatureRow(
                  icon: Icons.pie_chart_outline_rounded,
                  text: 'Top expenses and budget tracking',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Built with Flutter • 2026',
              style: TextStyle(
                color: ExpenseColors.muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.onClearFilters,
    required this.onAddTransaction,
    required this.onInfo,
  });

  final String greeting;
  final VoidCallback onClearFilters;
  final VoidCallback onAddTransaction;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 10, 4),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF46A99B), Color(0xFF3E8FD6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: ExpenseColors.navy.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Text(
              'JO',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Expense Tracker',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ExpenseColors.tealDark,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExpenseColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'John',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExpenseColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Clear filters',
            onPressed: onClearFilters,
            icon: const Icon(
              Icons.shuffle_rounded,
              color: ExpenseColors.ink,
              size: 23,
            ),
          ),
          IconButton(
            key: const Key('addTransactionFab'),
            tooltip: 'Add Transaction',
            onPressed: onAddTransaction,
            icon: const Icon(
              Icons.add_rounded,
              color: ExpenseColors.ink,
              size: 27,
            ),
          ),
          IconButton(
            tooltip: 'About',
            onPressed: onInfo,
            icon: const Icon(
              Icons.info_outline_rounded,
              color: ExpenseColors.ink,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.balance, required this.onBalancesTap});

  final double balance;
  final VoidCallback onBalancesTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: ExpenseColors.navy,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: ExpenseColors.navy.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -42,
            right: -26,
            child: _Blob(size: 124, color: ExpenseColors.blue),
          ),
          Positioned(
            top: 38,
            right: -24,
            child: _Blob(size: 84, color: ExpenseColors.yellow),
          ),
          Positioned(
            bottom: -38,
            left: -28,
            child: _Blob(size: 106, color: ExpenseColors.teal),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCurrency(balance),
                    key: const Key('balanceValue'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Spacer(),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const Key('myBalancesButton'),
                        borderRadius: BorderRadius.circular(999),
                        onTap: onBalancesTap,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'My Balances',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_downward_rounded,
                                  color: ExpenseColors.navy,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _IncomeExpenseCard extends StatelessWidget {
  const _IncomeExpenseCard({required this.summary});

  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: ExpenseColors.navy,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: ExpenseColors.navy.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -28,
            left: -22,
            child: _Blob(size: 64, color: ExpenseColors.sky),
          ),
          Positioned(
            bottom: -28,
            right: -20,
            child: _Blob(size: 64, color: ExpenseColors.orange),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryHalf(
                    icon: Icons.arrow_upward_rounded,
                    iconColor: const Color(0xFF3DDC84),
                    label: 'Income',
                    amount: summary.totalIncome,
                    valueKey: const Key('incomeTotal'),
                  ),
                ),
                Container(
                  width: 1,
                  height: 46,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                Expanded(
                  child: _SummaryHalf(
                    icon: Icons.arrow_downward_rounded,
                    iconColor: const Color(0xFFFF6B6B),
                    label: 'Expenses',
                    amount: summary.totalExpenses,
                    valueKey: const Key('expenseTotal'),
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

class _SummaryHalf extends StatelessWidget {
  const _SummaryHalf({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.amount,
    required this.valueKey,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final double amount;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatCurrency(amount),
                    key: valueKey,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.pillText});

  final String title;
  final String pillText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ExpenseColors.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ExpenseColors.teal,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            pillText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopExpenses extends StatelessWidget {
  const _TopExpenses({required this.transactions, required this.onCategoryTap});

  final List<Transaction> transactions;
  final ValueChanged<TransactionCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final totals = <TransactionCategory, double>{};
    for (final transaction in transactions) {
      if (transaction.isExpense) {
        totals[transaction.category] =
            (totals[transaction.category] ?? 0) + transaction.amount;
      }
    }
    final entries = totals.entries.where((entry) => entry.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(5).toList();

    if (top.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: ExpenseColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ExpenseColors.line),
        ),
        child: const Text(
          'No expenses yet. Add a transaction to see your top spending.',
          style: TextStyle(
            color: ExpenseColors.muted,
            fontSize: 12.5,
            height: 1.4,
          ),
        ),
      );
    }

    const colors = [
      ExpenseColors.orange,
      ExpenseColors.teal,
      ExpenseColors.blue,
      Color(0xFF8E7CF5),
      Color(0xFFE0A33A),
    ];

    return SizedBox(
      height: 130,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < top.length; i++)
              Padding(
                padding: EdgeInsets.only(right: i == top.length - 1 ? 0 : 12),
                child: _TopExpenseCard(
                  rank: i + 1,
                  category: top[i].key,
                  amount: top[i].value,
                  color: colors[i % colors.length],
                  onTap: () => onCategoryTap(top[i].key),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopExpenseCard extends StatelessWidget {
  const _TopExpenseCard({
    required this.rank,
    required this.category,
    required this.amount,
    required this.color,
    required this.onTap,
  });

  final int rank;
  final TransactionCategory category;
  final double amount;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 124,
      height: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('topExpense_${category.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 14),
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatCurrency(amount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.typeFilter,
    required this.categoryFilter,
    required this.onTypeChanged,
    required this.onCategoryChanged,
  });

  final TransactionType? typeFilter;
  final TransactionCategory? categoryFilter;
  final ValueChanged<TransactionType?> onTypeChanged;
  final ValueChanged<TransactionCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ExpenseColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ExpenseColors.line.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: ExpenseColors.navy.withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 16, color: ExpenseColors.tealDark),
              SizedBox(width: 6),
              Text(
                'Filters',
                style: TextStyle(
                  color: ExpenseColors.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  key: const Key('typeFilter_all'),
                  label: 'All',
                  selected: typeFilter == null,
                  onTap: () => onTypeChanged(null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  key: const Key('typeFilter_income'),
                  label: 'Income',
                  selected: typeFilter == TransactionType.income,
                  onTap: () => onTypeChanged(TransactionType.income),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  key: const Key('typeFilter_expense'),
                  label: 'Expense',
                  selected: typeFilter == TransactionType.expense,
                  onTap: () => onTypeChanged(TransactionType.expense),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                key: const Key('categoryFilter_all'),
                label: 'All categories',
                selected: categoryFilter == null,
                onTap: () => onCategoryChanged(null),
              ),
              for (final category in TransactionCategory.values)
                _FilterChip(
                  key: ValueKey('categoryFilter_${category.name}'),
                  label: category.label,
                  selected: categoryFilter == category,
                  onTap: () => onCategoryChanged(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? ExpenseColors.tealDark : ExpenseColors.background,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? ExpenseColors.tealDark : ExpenseColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : ExpenseColors.muted,
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      decoration: BoxDecoration(
        color: ExpenseColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ExpenseColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: ExpenseColors.background,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 24,
              color: ExpenseColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'No transactions match your filters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ExpenseColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onClear,
            child: const Text(
              'Clear filters',
              style: TextStyle(
                color: ExpenseColors.tealDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    super.key,
    required this.category,
    required this.spent,
    required this.total,
    this.onTap,
  });

  final TransactionCategory category;
  final double spent;
  final double total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final share = total <= 0 ? 0.0 : (spent / total).clamp(0.0, 1.0);
    final color = category.color;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(category.icon, size: 17, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ExpenseColors.ink,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          formatCurrency(spent),
                          style: const TextStyle(
                            color: ExpenseColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 6,
                        color: color.withValues(alpha: 0.14),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: share,
                          child: Container(color: color),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: ExpenseColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceSheetRow extends StatelessWidget {
  const _BalanceSheetRow({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ExpenseColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ExpenseColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ExpenseColors.muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStat extends StatelessWidget {
  const _CategoryStat({
    required this.label,
    required this.value,
    this.valueKey,
  });

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: ExpenseColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ExpenseColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ExpenseColors.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: valueKey,
              style: const TextStyle(
                color: ExpenseColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySheetItem extends StatelessWidget {
  const _CategorySheetItem({required this.transaction, required this.color});

  final Transaction transaction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ExpenseColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ExpenseColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 17,
              color: isIncome ? ExpenseColors.green : ExpenseColors.red,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExpenseColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isIncome ? 'Income' : 'Expense',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ExpenseColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '-'}${formatCurrency(transaction.amount)}',
            style: TextStyle(
              color: isIncome ? ExpenseColors.green : ExpenseColors.ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: ExpenseColors.tealDark),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: ExpenseColors.ink,
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuFeatureRow extends StatelessWidget {
  const _MenuFeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(icon, size: 17, color: ExpenseColors.tealDark),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: ExpenseColors.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.pie_chart_outline_rounded,
      activeIcon: Icons.pie_chart_rounded,
      label: 'Budget',
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: 'Activity',
    ),
    _NavItem(
      icon: Icons.menu_rounded,
      activeIcon: Icons.menu_open_rounded,
      label: 'Menu',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ExpenseColors.card,
        border: Border(
          top: BorderSide(color: ExpenseColors.line.withValues(alpha: 0.9)),
        ),
        boxShadow: [
          BoxShadow(
            color: ExpenseColors.navy.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentIndex == i
                              ? _items[i].activeIcon
                              : _items[i].icon,
                          size: 24,
                          color: currentIndex == i
                              ? ExpenseColors.tealDark
                              : ExpenseColors.muted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].label,
                          style: TextStyle(
                            color: currentIndex == i
                                ? ExpenseColors.tealDark
                                : ExpenseColors.muted,
                            fontSize: 11,
                            fontWeight: currentIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
