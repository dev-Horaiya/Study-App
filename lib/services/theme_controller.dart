import 'package:flutter/material.dart';
import 'local_storage_service.dart';

/// App-wide dark mode state. A single ValueNotifier is enough here since
/// there's only one toggle — no need to pull in a state management package.
class ThemeController {
  static final ThemeController instance = ThemeController._internal();
  ThemeController._internal();

  final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.light);
  final _storage = LocalStorageService();

  Future<void> loadSaved() async {
    final isDark = await _storage.getDarkMode();
    mode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setDarkMode(bool enabled) async {
    mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
    await _storage.setDarkMode(enabled);
  }

  bool get isDark => mode.value == ThemeMode.dark;
}
