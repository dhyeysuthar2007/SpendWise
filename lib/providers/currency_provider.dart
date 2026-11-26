import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/currencies.dart';
import '../model/currency_model.dart';

class CurrencyProvider extends ChangeNotifier {
  static const String _currencyKey = "selected_currency";

  CurrencyModel _selectedCurrency =
      worldCurrencies.firstWhere((e) => e.code == "INR");

  CurrencyModel get selectedCurrency => _selectedCurrency;

  Future<void> loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();

    final code = prefs.getString(_currencyKey) ?? "INR";

    _selectedCurrency = worldCurrencies.firstWhere(
      (currency) => currency.code == code,
      orElse: () => worldCurrencies.firstWhere((e) => e.code == "INR"),
    );

    notifyListeners();
  }

  Future<void> changeCurrency(CurrencyModel currency) async {
    _selectedCurrency = currency;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_currencyKey, currency.code);

    notifyListeners();
  }
}