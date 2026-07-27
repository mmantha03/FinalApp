import 'package:campus_budget/main.dart';
import 'package:campus_budget/models/budget_transaction.dart';
import 'package:campus_budget/services/budget_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('monthly budget can be changed to 1000', (tester) async {
    final storage = _MemoryBudgetStorage();
    await tester.pumpWidget(CampusBudgetApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit monthly budget'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '1000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text(r'Budget $1,000.00'), findsOneWidget);
    expect(storage.budget, 1000);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryBudgetStorage implements BudgetStorage {
  double? budget;

  @override
  Future<List<BudgetTransaction>> loadTransactions() async => [];

  @override
  Future<void> saveTransactions(List<BudgetTransaction> transactions) async {}

  @override
  Future<double?> loadMonthlyBudget() async => budget;

  @override
  Future<void> saveMonthlyBudget(double budget) async {
    this.budget = budget;
  }
}
