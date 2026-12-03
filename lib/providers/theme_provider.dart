import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_constants.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _isEasyMode = false;

  bool get isDarkMode => _isDarkMode;
  bool get isEasyMode => _isEasyMode;
  double get textScaleFactor => _isEasyMode ? 1.25 : 1.0;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.prefIsDarkMode) ?? false;
    _isEasyMode = prefs.getBool(AppConstants.prefIsEasyMode) ?? false;
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsDarkMode, value);
    notifyListeners();
  }

  Future<void> toggleEasyMode(bool value) async {
    _isEasyMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsEasyMode, value);
    notifyListeners();
  }
}
