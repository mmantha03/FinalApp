enum TransactionType { expense, income }

enum TransactionCategory {
  food,
  school,
  transportation,
  housing,
  entertainment,
  health,
  work,
  other,
}

class BudgetTransaction {
  const BudgetTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String note;

  BudgetTransaction copyWith({
    String? title,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? date,
    String? note,
  }) {
    return BudgetTransaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.name,
      'category': category.name,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) {
    final amountValue = json['amount'];
    final parsedAmount = amountValue is num
        ? amountValue.toDouble()
        : double.tryParse(amountValue?.toString() ?? '');

    return BudgetTransaction(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled',
      amount: parsedAmount ?? 0,
      type: TransactionType.values.firstWhere(
        (type) => type.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      category: TransactionCategory.values.firstWhere(
        (category) => category.name == json['category'],
        orElse: () => TransactionCategory.other,
      ),
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      note: json['note']?.toString() ?? '',
    );
  }
}
