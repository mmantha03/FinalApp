import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/budget_transaction.dart';

abstract class BudgetStorage {
  Future<List<BudgetTransaction>> loadTransactions();

  Future<void> saveTransactions(List<BudgetTransaction> transactions);

  Future<double?> loadMonthlyBudget();

  Future<void> saveMonthlyBudget(double budget);
}

class SharedPreferencesBudgetStorage implements BudgetStorage {
  static const _transactionsKey = 'budget_transactions';
  static const _monthlyBudgetKey = 'monthly_budget';

  @override
  Future<List<BudgetTransaction>> loadTransactions() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(_transactionsKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(savedData);
    if (decoded is! List) {
      throw const FormatException('Saved transaction data is not valid.');
    }

    return decoded
        .whereType<Map>()
        .map(
          (item) => BudgetTransaction.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((transaction) => transaction.id.isNotEmpty)
        .toList();
  }

  @override
  Future<void> saveTransactions(List<BudgetTransaction> transactions) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      transactions.map((transaction) => transaction.toJson()).toList(),
    );
    final saved = await preferences.setString(_transactionsKey, encoded);

    if (!saved) {
      throw StateError('The transaction could not be saved.');
    }
  }

  @override
  Future<double?> loadMonthlyBudget() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_monthlyBudgetKey);
  }

  @override
  Future<void> saveMonthlyBudget(double budget) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setDouble(_monthlyBudgetKey, budget);

    if (!saved) {
      throw StateError('The monthly budget could not be saved.');
    }
  }
}
