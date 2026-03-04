import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  bool isDarkMode = true;

  void toggleTheme(bool value) {
    isDarkMode = value;
    notifyListeners();
  }

  // COLORS
  Color get background =>
      isDarkMode ? const Color(0xFF0C1825) : const Color(0xFFF4F6F8);

  Color get surface =>
      isDarkMode ? const Color(0xFF16273E) : Colors.white;

  Color get accent =>
      isDarkMode ? const Color(0xFF48D1CC) : const Color(0xFF1E6F78);

  Color get text =>
      isDarkMode ? Colors.white : const Color(0xFF0C1825);

  Color get mutedText =>
      isDarkMode ? Colors.white70 : Colors.black54;
}
