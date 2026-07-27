import 'package:flutter/foundation.dart';

import '../models/budget_transaction.dart';
import '../services/budget_storage.dart';

class BudgetController extends ChangeNotifier {
  BudgetController(this._storage);

  final BudgetStorage _storage;
  List<BudgetTransaction> _transactions = [];
  double _monthlyBudget = 600;
  bool _isLoading = true;
  String? _loadError;
  String? _actionError;

  List<BudgetTransaction> get transactions => List.unmodifiable(_transactions);
  double get monthlyBudget => _monthlyBudget;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  String? get actionError => _actionError;

  Future<void> initialize() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _storage.loadTransactions(),
        _storage.loadMonthlyBudget(),
      ]);
      _transactions = results[0] as List<BudgetTransaction>;
      _monthlyBudget = (results[1] as double?) ?? 600;
      _sortTransactions();
    } catch (_) {
      _loadError =
          'Check the device storage and try again. Your existing data was not changed.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<BudgetTransaction> transactionsForMonth(DateTime month) {
    return _transactions
        .where(
          (transaction) =>
              transaction.date.year == month.year &&
              transaction.date.month == month.month,
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double totalForType(DateTime month, TransactionType type) {
    return transactionsForMonth(month)
        .where((transaction) => transaction.type == type)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  Map<TransactionCategory, double> spendingByCategory(DateTime month) {
    final totals = <TransactionCategory, double>{};
    for (final transaction in transactionsForMonth(month)) {
      if (transaction.type == TransactionType.expense) {
        totals.update(
          transaction.category,
          (amount) => amount + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
    }
    return totals;
  }

  Future<bool> addTransaction(BudgetTransaction transaction) async {
    return _saveTransactionList([..._transactions, transaction]);
  }

  Future<bool> updateTransaction(BudgetTransaction updated) async {
    final index = _transactions.indexWhere(
      (transaction) => transaction.id == updated.id,
    );
    if (index == -1) {
      _actionError = 'That transaction could not be found.';
      notifyListeners();
      return false;
    }

    final next = [..._transactions];
    next[index] = updated;
    return _saveTransactionList(next);
  }

  Future<bool> deleteTransaction(String id) async {
    final next = _transactions
        .where((transaction) => transaction.id != id)
        .toList();
    return _saveTransactionList(next);
  }

  Future<bool> setMonthlyBudget(double amount) async {
    final previous = _monthlyBudget;
    _monthlyBudget = amount;
    _actionError = null;
    notifyListeners();

    try {
      await _storage.saveMonthlyBudget(amount);
      return true;
    } catch (_) {
      _monthlyBudget = previous;
      _actionError = 'The monthly budget could not be saved.';
      notifyListeners();
      return false;
    }
  }

  void clearActionError() {
    _actionError = null;
  }

  Future<bool> _saveTransactionList(
    List<BudgetTransaction> nextTransactions,
  ) async {
    final previous = _transactions;
    _transactions = nextTransactions;
    _sortTransactions();
    _actionError = null;
    notifyListeners();

    try {
      await _storage.saveTransactions(_transactions);
      return true;
    } catch (_) {
      _transactions = previous;
      _sortTransactions();
      _actionError = 'The change could not be saved. Please try again.';
      notifyListeners();
      return false;
    }
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }
}
