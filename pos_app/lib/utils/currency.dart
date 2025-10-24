import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _fmt = NumberFormat.simpleCurrency();

  static String format(double value) => _fmt.format(value);
}
