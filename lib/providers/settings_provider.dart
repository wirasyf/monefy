
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../utils/haptic_helper.dart';

class SettingsProvider with ChangeNotifier {
  bool _isPinEnabled = false;
  String? _pin;
  ThemeMode _themeMode = ThemeMode.light;
  bool _isReminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  String _language = 'id'; // Default to Indonesian
  bool _isBiometricEnabled = false;
  bool _isHapticEnabled = true;
  bool _canCheckBiometrics = false;
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool get isPinEnabled => _isPinEnabled;
  String? get pin => _pin;
  ThemeMode get themeMode => _themeMode;
  bool get isReminderEnabled => _isReminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;
  String get language => _language;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isHapticEnabled => _isHapticEnabled;
  bool get canCheckBiometrics => _canCheckBiometrics;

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
    
    _language = prefs.getString('language') ?? 'id';
    
    _isBiometricEnabled = prefs.getBool('isBiometricEnabled') ?? false;
    _isHapticEnabled = prefs.getBool('isHapticEnabled') ?? true;
    AppHaptics.enabled = _isHapticEnabled;

    await checkBiometricSupport();
    
    notifyListeners();
  }

  Future<void> checkBiometricSupport() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      _canCheckBiometrics = canCheck || isSupported;
    } catch (_) {
      _canCheckBiometrics = false;
    }
  }

  Future<bool> authenticateBiometric({String reason = 'Authenticate to unlock'}) async {
    try {
      if (!_canCheckBiometrics) return false;
      return await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _isBiometricEnabled = enabled;
    await prefs.setBool('isBiometricEnabled', enabled);
    notifyListeners();
  }

  Future<void> setHapticEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    _isHapticEnabled = enabled;
    AppHaptics.enabled = enabled;
    await prefs.setBool('isHapticEnabled', enabled);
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
      _isBiometricEnabled = false;
      await prefs.setBool('isBiometricEnabled', false);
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

  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    _language = lang;
    await prefs.setString('language', lang);
    notifyListeners();
  }
}
