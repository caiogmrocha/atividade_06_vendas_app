import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsViewModel extends ChangeNotifier {
  static const darkModeKey = 'is_dark_mode';

  SettingsViewModel(this._preferences) : _isDarkMode = _preferences.getBool(darkModeKey) ?? false;

  final SharedPreferences _preferences;
  bool _isDarkMode;

  bool get isDarkMode => _isDarkMode;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await _preferences.setBool(darkModeKey, _isDarkMode);
  }
}
