import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  static const int defaultColorValue = 0xFF174C3B;

  static final ValueNotifier<Color> seedColor =
      ValueNotifier<Color>(const Color(defaultColorValue));
  static final ValueNotifier<bool> darkMode = ValueNotifier<bool>(false);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    seedColor.value = Color(prefs.getInt('theme_seed_color') ?? defaultColorValue);
    darkMode.value = prefs.getBool('theme_dark_mode') ?? false;
  }

  static Future<void> setColor(Color color) async {
    seedColor.value = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_seed_color', color.toARGB32());
  }

  static Future<void> setDarkMode(bool enabled) async {
    darkMode.value = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_dark_mode', enabled);
  }

  static const List<Color> availableColors = [
    Color(0xFF174C3B),
    Color(0xFF2364AA),
    Color(0xFF7A3448),
    Color(0xFF6941A5),
    Color(0xFFB96520),
    Color(0xFF287A78),
  ];
}
