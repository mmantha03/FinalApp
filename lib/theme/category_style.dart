import 'package:flutter/material.dart';

import '../models/budget_transaction.dart';

extension TransactionCategoryStyle on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food:
        return 'Food';
      case TransactionCategory.school:
        return 'School';
      case TransactionCategory.transportation:
        return 'Transportation';
      case TransactionCategory.housing:
        return 'Housing';
      case TransactionCategory.entertainment:
        return 'Entertainment';
      case TransactionCategory.health:
        return 'Health';
      case TransactionCategory.work:
        return 'Work';
      case TransactionCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionCategory.food:
        return Icons.restaurant_outlined;
      case TransactionCategory.school:
        return Icons.school_outlined;
      case TransactionCategory.transportation:
        return Icons.directions_bus_outlined;
      case TransactionCategory.housing:
        return Icons.home_outlined;
      case TransactionCategory.entertainment:
        return Icons.movie_outlined;
      case TransactionCategory.health:
        return Icons.favorite_border;
      case TransactionCategory.work:
        return Icons.work_outline;
      case TransactionCategory.other:
        return Icons.receipt_long_outlined;
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food:
        return const Color(0xFFD85D45);
      case TransactionCategory.school:
        return const Color(0xFF3D6EB0);
      case TransactionCategory.transportation:
        return const Color(0xFF4E7A62);
      case TransactionCategory.housing:
        return const Color(0xFF8B5E83);
      case TransactionCategory.entertainment:
        return const Color(0xFFC58B2A);
      case TransactionCategory.health:
        return const Color(0xFFC84F70);
      case TransactionCategory.work:
        return const Color(0xFF347B74);
      case TransactionCategory.other:
        return const Color(0xFF6D7478);
    }
  }
}

extension TransactionTypeStyle on TransactionType {
  String get label => this == TransactionType.expense ? 'Expense' : 'Income';
}
