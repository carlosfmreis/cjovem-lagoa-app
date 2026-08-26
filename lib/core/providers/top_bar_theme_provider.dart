import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/models/top_bar_themes.dart';

class TopBarThemeProvider with ChangeNotifier {
  TopBarThemes _currentTheme = TopBarThemes.white;

  TopBarThemes get currentTheme => _currentTheme;

  void set(TopBarThemes theme) {
    if (_currentTheme != theme) {
      _currentTheme = theme;
      notifyListeners();
    }
  }
}
