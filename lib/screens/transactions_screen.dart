import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/budget_controller.dart';
import '../models/budget_transaction.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import '../widgets/empty_state.dart';
import '../widgets/month_selector.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onAddTransaction,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onAddTransaction;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  TransactionType? _selectedType;
  TransactionCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final allTransactions = controller.transactionsForMonth(widget.month);
    final query = _searchController.text.trim().toLowerCase();

    final filteredTransactions = allTransactions.where((transaction) {
      final matchesSearch =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.note.toLowerCase().contains(query) ||
          transaction.category.label.toLowerCase().contains(query);
      final matchesType =
          _selectedType == null || transaction.type == _selectedType;
      final matchesCategory =
          _selectedCategory == null ||
          transaction.category == _selectedCategory;
      return matchesSearch && matchesType && matchesCategory;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(
            children: [
              MonthSelector(
                month: widget.month,
                onPrevious: widget.onPreviousMonth,
                onNext: widget.onNextMonth,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search transactions',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _selectedType == null,
                      onSelected: (_) {
                        setState(() => _selectedType = null);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Expenses'),
                      selected: _selectedType == TransactionType.expense,
                      onSelected: (_) {
                        setState(() => _selectedType = TransactionType.expense);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _selectedType == TransactionType.income,
                      onSelected: (_) {
                        setState(() => _selectedType = TransactionType.income);
                      },
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<TransactionCategory?>(
                      tooltip: 'Filter by category',
                      onSelected: (category) {
                        setState(() => _selectedCategory = category);
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem<TransactionCategory?>(
                          child: Text('All categories'),
                        ),
                        ...TransactionCategory.values.map(
                          (category) => PopupMenuItem<TransactionCategory?>(
                            value: category,
                            child: Row(
                              children: [
                                Icon(category.icon, size: 18),
                                const SizedBox(width: 10),
                                Text(category.label),
                              ],
                            ),
                          ),
                        ),
                      ],
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: _selectedCategory == null
                              ? AppColors.surface
                              : const Color(0xFFD8ECE7),
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.filter_list, size: 18),
                            const SizedBox(width: 7),
                            Text(
                              _selectedCategory?.label ?? 'Category',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    '${filteredTransactions.length} result${filteredTransactions.length == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  const Spacer(),
                  if (query.isNotEmpty ||
                      _selectedType != null ||
                      _selectedCategory != null)
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: allTransactions.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions this month',
                  message:
                      'Add an expense or income record to start tracking this month.',
                  actionLabel: 'Add transaction',
                  onAction: widget.onAddTransaction,
                )
              : filteredTransactions.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  title: 'No matching transactions',
                  message:
                      'Try a different search or clear one of the filters.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  itemCount: filteredTransactions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];
                    return Dismissible(
                      key: ValueKey(transaction.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) =>
                          _confirmDelete(context, transaction),
                      onDismissed: (_) async {
                        final success = await context
                            .read<BudgetController>()
                            .deleteTransaction(transaction.id);
                        if (!success && context.mounted) {
                          _showSaveError(context);
                        }
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 18),
                        decoration: BoxDecoration(
                          color: AppColors.expense,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      child: TransactionTile(
                        transaction: transaction,
                        onTap: () => _openDetails(context, transaction),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedType = null;
      _selectedCategory = null;
    });
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    BudgetTransaction transaction,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete transaction?'),
            content: Text(
              '"${transaction.title}" will be removed from your budget.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.expense,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _openDetails(BuildContext context, BudgetTransaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transactionId: transaction.id),
      ),
    );
  }

  void _showSaveError(BuildContext context) {
    final controller = context.read<BudgetController>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(controller.actionError ?? 'The change was not saved.'),
      ),
    );
  }
}
