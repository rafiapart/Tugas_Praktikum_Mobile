import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _nama = '';

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String get nama => _nama;
  bool get adaNama => _nama.isNotEmpty;

  static const String _themeKey = 'theme_key';
  static const String _namaKey = 'nama_key';

  ThemeProvider() {
    _loadData();
  }

  // Muat tema dan nama sekaligus saat app dibuka
  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;
    _nama = prefs.getString(_namaKey) ?? '';

    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void toggleTheme(bool isOn) async {
    _themeMode = isOn ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isOn);
  }

  Future<void> simpanNama(String nama) async {
    _nama = nama.trim();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_namaKey, _nama);
  }

  Future<void> hapusNama() async {
    _nama = '';
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_namaKey);
  }
}