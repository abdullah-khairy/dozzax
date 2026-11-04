import 'package:intl/intl.dart';

class CurrencyAmounts {
  static const double usdToEgpRate = 54;

  static double usdToEgp(num amountUsd) => amountUsd * usdToEgpRate;

  static String formatEgp(num amountEgp) =>
      '${NumberFormat('#,##0.00').format(amountEgp)} ج.م';
}
