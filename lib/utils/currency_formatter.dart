import '../model/currency_model.dart';

class CurrencyFormatter {
  static String format(
      CurrencyModel currency,
      double amount,
      ) {
    return "${currency.symbol}${amount.toStringAsFixed(2)}";
  }
}