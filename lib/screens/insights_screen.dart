import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/budget_controller.dart';
import '../models/budget_transaction.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/month_selector.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final expenses = controller.totalForType(month, TransactionType.expense);
    final income = controller.totalForType(month, TransactionType.income);
    final budget = controller.monthlyBudget;
    final progress = budget == 0 ? 0.0 : expenses / budget;
    final categoryTotals = controller.spendingByCategory(month).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final expenseCount = controller
        .transactionsForMonth(month)
        .where((transaction) => transaction.type == TransactionType.expense)
        .length;
    final averageExpense = expenseCount == 0 ? 0.0 : expenses / expenseCount;
    final remaining = budget - expenses;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      children: [
        MonthSelector(
          month: month,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MONTHLY SPENDING',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.mutedText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currencyFormat.format(expenses),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _editBudget(context, budget),
                      tooltip: 'Edit monthly budget',
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 9,
                    backgroundColor: const Color(0xFFE4EAEC),
                    valueColor: AlwaysStoppedAnimation(
                      expenses > budget ? AppColors.expense : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        remaining >= 0
                            ? '${currencyFormat.format(remaining)} remaining'
                            : '${currencyFormat.format(remaining.abs())} over budget',
                        style: TextStyle(
                          color: remaining >= 0
                              ? AppColors.primary
                              : AppColors.expense,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'Budget ${currencyFormat.format(budget)}',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _InsightStat(
                label: 'Income',
                value: currencyFormat.format(income),
                color: AppColors.income,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _InsightStat(
                label: 'Average expense',
                value: currencyFormat.format(averageExpense),
                color: AppColors.expense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Spending by category',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (categoryTotals.isEmpty)
          const EmptyState(
            icon: Icons.donut_large_outlined,
            title: 'No spending to summarize',
            message:
                'Expense categories will appear here after you add transactions.',
          )
        else
          ...categoryTotals.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CategoryBar(
                category: entry.key,
                amount: entry.value,
                total: expenses,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _editBudget(BuildContext context, double currentBudget) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _BudgetDialog(currentBudget: currentBudget),
    );

    if (amount == null || !context.mounted) {
      return;
    }

    final success = await context.read<BudgetController>().setMonthlyBudget(
      amount,
    );
    if (!success && context.mounted) {
      final error = context.read<BudgetController>().actionError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'The budget was not saved.')),
      );
    }
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.currentBudget});

  final double currentBudget;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentBudget.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final amount = double.tryParse(_controller.text);
    if (amount == null || amount <= 0) {
      setState(() {
        _errorText = 'Enter an amount greater than zero';
      });
      return;
    }

    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Monthly budget'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        decoration: InputDecoration(
          labelText: 'Spending limit',
          prefixText: r'$ ',
          errorText: _errorText,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _InsightStat extends StatelessWidget {
  const _InsightStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.mutedText,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.amount,
    required this.total,
  });

  final TransactionCategory category;
  final double amount;
  final double total;

  @override
  Widget build(BuildContext context) {
    final portion = total == 0 ? 0.0 : amount / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: category.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(category.icon, color: category.color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        currencyFormat.format(amount),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: portion,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE7ECEE),
                      valueColor: AlwaysStoppedAnimation(category.color),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${(portion * 100).round()}% of spending',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
