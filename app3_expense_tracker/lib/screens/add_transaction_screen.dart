import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/category_style.dart';
import '../utils/formatters.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, required this.nextId});

  final int nextId;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.food;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final transaction = Transaction(
      id: widget.nextId,
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _category,
      type: _type,
      date: _selectedDate,
    );
    Navigator.of(context).pop(transaction);
  }

  double get _previewAmount {
    final value = double.tryParse(_amountController.text.trim());
    if (value == null || value <= 0) return 0;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _category.color;

    return Scaffold(
      backgroundColor: ExpenseColors.background,
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: ExpenseColors.background,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton.icon(
            key: const Key('saveTransactionButton'),
            onPressed: _save,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
            label: const Text('Save Transaction'),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: ExpenseColors.navy,
                        borderRadius: BorderRadius.circular(22),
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
                          Row(
                            children: [
                              Icon(
                                _type == TransactionType.income
                                    ? Icons.arrow_upward_rounded
                                    : Icons.arrow_downward_rounded,
                                size: 16,
                                color: _type == TransactionType.income
                                    ? const Color(0xFF3DDC84)
                                    : const Color(0xFFFF7B7B),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${_type.label} preview',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _category.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              formatCurrency(_previewAmount),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SegmentedButton<TransactionType>(
                      key: const Key('transactionTypeToggle'),
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        backgroundColor: ExpenseColors.card,
                        foregroundColor: ExpenseColors.ink,
                        selectedBackgroundColor: ExpenseColors.navy,
                        selectedForegroundColor: Colors.white,
                        side: const BorderSide(color: ExpenseColors.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: TransactionType.expense,
                          label: Text('Expense'),
                          icon: Icon(Icons.arrow_upward_rounded, size: 17),
                        ),
                        ButtonSegment(
                          value: TransactionType.income,
                          label: Text('Income'),
                          icon: Icon(Icons.arrow_downward_rounded, size: 17),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (selection) {
                        setState(() => _type = selection.first);
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'TRANSACTION DETAILS',
                      style: TextStyle(
                        color: ExpenseColors.muted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('transactionTitleField'),
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(
                        color: ExpenseColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g. Lunch',
                        prefixIcon: Icon(Icons.receipt_long_outlined, size: 20),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a title.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('transactionAmountField'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      style: const TextStyle(
                        color: ExpenseColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        hintText: '0.00',
                        prefixText: '\u20a6 ',
                        prefixIcon: Icon(Icons.payments_outlined, size: 20),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Enter an amount.';
                        final amount = double.tryParse(text);
                        if (amount == null) return 'Enter a valid amount.';
                        if (amount <= 0) {
                          return 'Amount must be greater than zero.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        prefixIcon: Icon(Icons.category_outlined, size: 20),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<TransactionCategory>(
                          key: const Key('transactionCategoryDropdown'),
                          value: _category,
                          isExpanded: true,
                          dropdownColor: ExpenseColors.card,
                          borderRadius: BorderRadius.circular(16),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: ExpenseColors.muted,
                            size: 20,
                          ),
                          style: const TextStyle(
                            color: ExpenseColors.ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                          items: TransactionCategory.values
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category,
                                  child: Row(
                                    children: [
                                      Icon(
                                        category.icon,
                                        size: 17,
                                        color: category.color,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(category.label),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Material(
                      color: ExpenseColors.card,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        key: const Key('datePickerTile'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: ExpenseColors.line),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: categoryColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.calendar_month_outlined,
                                  size: 18,
                                  color: categoryColor,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Date',
                                      style: TextStyle(
                                        color: ExpenseColors.muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatDate(_selectedDate),
                                      style: const TextStyle(
                                        color: ExpenseColors.ink,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.edit_calendar_outlined,
                                size: 19,
                                color: ExpenseColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
