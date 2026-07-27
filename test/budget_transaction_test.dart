import 'package:campus_budget/models/budget_transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('transaction converts to JSON and back', () {
    final original = BudgetTransaction(
      id: 'transaction-1',
      title: 'Textbook',
      amount: 79.99,
      type: TransactionType.expense,
      category: TransactionCategory.school,
      date: DateTime(2026, 7, 20),
      note: 'Used copy',
    );

    final restored = BudgetTransaction.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.amount, original.amount);
    expect(restored.type, original.type);
    expect(restored.category, original.category);
    expect(restored.date, original.date);
    expect(restored.note, original.note);
  });
}
