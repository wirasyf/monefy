
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';

class SettingsProvider with ChangeNotifier {
  bool _isPinEnabled = false;
  String? _pin;
  ThemeMode _themeMode = ThemeMode.light;

  bool get isPinEnabled => _isPinEnabled;
  String? get pin => _pin;
  ThemeMode get themeMode => _themeMode;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isPinEnabled = prefs.getBool('isPinEnabled') ?? false;
    _pin = prefs.getString('pin');
    
    final themeIndex = prefs.getInt('themeMode') ?? ThemeMode.light.index;
    _themeMode = ThemeMode.values[themeIndex];
    
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = mode;
    await prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  Future<void> setPinEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _isPinEnabled = enabled;
    await prefs.setBool('isPinEnabled', enabled);
    if (!enabled) {
      _pin = null;
      await prefs.remove('pin');
    }
    notifyListeners();
  }

  Future<void> savePin(String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    _pin = newPin;
    await prefs.setString('pin', newPin);
    notifyListeners();
  }
}
