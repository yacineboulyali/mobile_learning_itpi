import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadTheme();
  }

  void setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode.toString());
  }

  double _textScale = 1.0;
  double get textScale => _textScale;

  void setTextScale(double scale) async {
    _textScale = scale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('textScale', scale);
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    final scale = prefs.getDouble('textScale');
    if (scale != null) {
      _textScale = scale;
    }

    final themeString = prefs.getString('themeMode');
    if (themeString != null) {
      if (themeString == ThemeMode.light.toString()) {
        _themeMode = ThemeMode.light;
      } else if (themeString == ThemeMode.dark.toString()) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.system;
      }
    }
    notifyListeners();
  }
}
