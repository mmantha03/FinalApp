import 'package:campus_budget/controllers/budget_controller.dart';
import 'package:campus_budget/models/budget_transaction.dart';
import 'package:campus_budget/services/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetController', () {
    test('adds transactions and calculates monthly totals', () async {
      final storage = MemoryBudgetStorage();
      final controller = BudgetController(storage);
      await controller.initialize();

      final month = DateTime(2026, 7);
      await controller.addTransaction(
        BudgetTransaction(
          id: '1',
          title: 'Groceries',
          amount: 45.25,
          type: TransactionType.expense,
          category: TransactionCategory.food,
          date: DateTime(2026, 7, 8),
        ),
      );
      await controller.addTransaction(
        BudgetTransaction(
          id: '2',
          title: 'Paycheck',
          amount: 300,
          type: TransactionType.income,
          category: TransactionCategory.work,
          date: DateTime(2026, 7, 10),
        ),
      );

      expect(controller.totalForType(month, TransactionType.expense), 45.25);
      expect(controller.totalForType(month, TransactionType.income), 300);
      expect(storage.transactions, hasLength(2));
    });

    test('updates and deletes a saved transaction', () async {
      final original = BudgetTransaction(
        id: '1',
        title: 'Coffee',
        amount: 4,
        type: TransactionType.expense,
        category: TransactionCategory.food,
        date: DateTime(2026, 7, 1),
      );
      final storage = MemoryBudgetStorage(transactions: [original]);
      final controller = BudgetController(storage);
      await controller.initialize();

      final updated = original.copyWith(amount: 5.50);
      expect(await controller.updateTransaction(updated), isTrue);
      expect(controller.transactions.single.amount, 5.50);

      expect(await controller.deleteTransaction(original.id), isTrue);
      expect(controller.transactions, isEmpty);
    });

    test('groups expenses by category', () async {
      final storage = MemoryBudgetStorage(
        transactions: [
          BudgetTransaction(
            id: '1',
            title: 'Lunch',
            amount: 12,
            type: TransactionType.expense,
            category: TransactionCategory.food,
            date: DateTime(2026, 7, 2),
          ),
          BudgetTransaction(
            id: '2',
            title: 'Dinner',
            amount: 18,
            type: TransactionType.expense,
            category: TransactionCategory.food,
            date: DateTime(2026, 7, 3),
          ),
          BudgetTransaction(
            id: '3',
            title: 'Bus pass',
            amount: 25,
            type: TransactionType.expense,
            category: TransactionCategory.transportation,
            date: DateTime(2026, 7, 4),
          ),
        ],
      );
      final controller = BudgetController(storage);
      await controller.initialize();

      final totals = controller.spendingByCategory(DateTime(2026, 7));
      expect(totals[TransactionCategory.food], 30);
      expect(totals[TransactionCategory.transportation], 25);
    });
  });
}

class MemoryBudgetStorage implements BudgetStorage {
  MemoryBudgetStorage({List<BudgetTransaction>? transactions, this.budget})
    : transactions = [...?transactions];

  List<BudgetTransaction> transactions;
  double? budget;

  @override
  Future<List<BudgetTransaction>> loadTransactions() async {
    return [...transactions];
  }

  @override
  Future<void> saveTransactions(List<BudgetTransaction> transactions) async {
    this.transactions = [...transactions];
  }

  @override
  Future<double?> loadMonthlyBudget() async => budget;

  @override
  Future<void> saveMonthlyBudget(double budget) async {
    this.budget = budget;
  }
}
