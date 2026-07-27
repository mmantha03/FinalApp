import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
final shortDateFormat = DateFormat('MMM d, yyyy');
final compactDateFormat = DateFormat('MMM d');
final monthFormat = DateFormat('MMMM yyyy');
