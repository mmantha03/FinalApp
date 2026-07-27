import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/budget_controller.dart';
import '../models/budget_transaction.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/month_selector.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onAddTransaction,
    required this.onViewAll,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onAddTransaction;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final transactions = controller.transactionsForMonth(month);
    final income = controller.totalForType(month, TransactionType.income);
    final expenses = controller.totalForType(month, TransactionType.expense);
    final balance = income - expenses;
    final budget = controller.monthlyBudget;
    final budgetProgress = budget == 0 ? 0.0 : expenses / budget;
    final recentTransactions = transactions.take(4).toList();

    final expenseTransactions = transactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .toList();
    final averageExpense = expenseTransactions.isEmpty
        ? 0.0
        : expenses / expenseTransactions.length;
    final categoryTotals = controller.spendingByCategory(month).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategory = categoryTotals.isEmpty
        ? 'None yet'
        : categoryTotals.first.key.label;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      children: [
        MonthSelector(
          month: month,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 8),
        _BalancePanel(
          balance: balance,
          income: income,
          expenses: expenses,
          budget: budget,
          progress: budgetProgress,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _QuickStat(
                icon: Icons.receipt_long_outlined,
                label: 'Transactions',
                value: transactions.length.toString(),
                iconColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickStat(
                icon: Icons.calculate_outlined,
                label: 'Average expense',
                value: currencyFormat.format(averageExpense),
                iconColor: AppColors.expense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _QuickStat(
          icon: Icons.category_outlined,
          label: 'Top spending category',
          value: topCategory,
          iconColor: AppColors.accent,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent activity',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (transactions.isNotEmpty)
              TextButton(onPressed: onViewAll, child: const Text('View all')),
          ],
        ),
        const SizedBox(height: 8),
        if (transactions.isEmpty)
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Start your monthly budget',
            message:
                'Add income and expenses to see your balance, spending progress, and category summary.',
            actionLabel: 'Add transaction',
            onAction: onAddTransaction,
          )
        else
          ...recentTransactions.map(
            (transaction) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TransactionTile(
                transaction: transaction,
                onTap: () => _openDetails(context, transaction),
              ),
            ),
          ),
      ],
    );
  }

  void _openDetails(BuildContext context, BudgetTransaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transactionId: transaction.id),
      ),
    );
  }
}

class _BalancePanel extends StatelessWidget {
  const _BalancePanel({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.budget,
    required this.progress,
  });

  final double balance;
  final double income;
  final double expenses;
  final double budget;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final isOverBudget = expenses > budget;
    final displayProgress = progress.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT BALANCE',
            style: TextStyle(
              color: Color(0xFFB9CDD1),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              currencyFormat.format(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _PanelMetric(
                  label: 'Income',
                  value: currencyFormat.format(income),
                  color: const Color(0xFF75D8BA),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PanelMetric(
                  label: 'Spent',
                  value: currencyFormat.format(expenses),
                  color: const Color(0xFFFFA38E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  isOverBudget ? 'Monthly budget exceeded' : 'Monthly budget',
                  style: const TextStyle(
                    color: Color(0xFFDCE7E9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${currencyFormat.format(expenses)} of ${currencyFormat.format(budget)}',
                style: const TextStyle(color: Color(0xFFDCE7E9), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: displayProgress,
              minHeight: 7,
              backgroundColor: const Color(0xFF3A555B),
              valueColor: AlwaysStoppedAnimation(
                isOverBudget ? AppColors.expense : AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelMetric extends StatelessWidget {
  const _PanelMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFB9CDD1), fontSize: 12),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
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
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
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
