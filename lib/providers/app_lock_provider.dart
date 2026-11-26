import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLockProvider extends ChangeNotifier {
  bool _isEnabled = false;
  String _pin = "";

  bool get isEnabled => _isEnabled;
  String get pin => _pin;

Future<void> load() async {
  final prefs = await SharedPreferences.getInstance();

  _isEnabled = prefs.getBool("app_lock") ?? false;
  _pin = prefs.getString("app_pin") ?? "";

  print("Loaded PIN: $_pin");
  print("Loaded App Lock: $_isEnabled");

  notifyListeners();
}

Future<void> savePin(String pin) async {
  final prefs = await SharedPreferences.getInstance();

  _pin = pin;
  _isEnabled = true;

  await prefs.setString("app_pin", pin);
  await prefs.setBool("app_lock", true);

  print("PIN Saved: $_pin");
  print("App Lock Enabled: $_isEnabled");

  notifyListeners();
}

  Future<void> disable() async {
    final prefs = await SharedPreferences.getInstance();

    _isEnabled = false;

    await prefs.setBool("app_lock", false);

    notifyListeners();
  }

  bool verifyPin(String enteredPin) {
    return enteredPin == _pin;
  }
}