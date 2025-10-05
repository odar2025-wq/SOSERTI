import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TemaController with ChangeNotifier {
  final SharedPreferences prefs;
  ThemeMode _themeMode = ThemeMode.system;

  TemaController(this.prefs) {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;

  void _loadTheme() {
    String? theme = prefs.getString('modoTema');
    switch (theme) {
      case 'claro':
        _themeMode = ThemeMode.light;
        break;
      case 'oscuro':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  void setTheme(ThemeMode themeMode) {
    _themeMode = themeMode;
    prefs.setString('modoTema', themeMode.toString().split('.').last);
    notifyListeners();
  }
}
