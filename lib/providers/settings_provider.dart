
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';

class SettingsProvider with ChangeNotifier {
  bool _isPinEnabled = false;
  String? _pin;
  ThemeMode _themeMode = ThemeMode.light;
  bool _isReminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  bool get isPinEnabled => _isPinEnabled;
  String? get pin => _pin;
  ThemeMode get themeMode => _themeMode;
  bool get isReminderEnabled => _isReminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isPinEnabled = prefs.getBool('isPinEnabled') ?? false;
    _pin = prefs.getString('pin');
    
    final themeIndex = prefs.getInt('themeMode') ?? ThemeMode.light.index;
    _themeMode = ThemeMode.values[themeIndex];

    _isReminderEnabled = prefs.getBool('isReminderEnabled') ?? false;
    final reminderHour = prefs.getInt('reminderHour') ?? 20;
    final reminderMinute = prefs.getInt('reminderMinute') ?? 0;
    _reminderTime = TimeOfDay(hour: reminderHour, minute: reminderMinute);
    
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

  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _isReminderEnabled = enabled;
    await prefs.setBool('isReminderEnabled', enabled);
    notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    _reminderTime = time;
    await prefs.setInt('reminderHour', time.hour);
    await prefs.setInt('reminderMinute', time.minute);
    notifyListeners();
  }
}
