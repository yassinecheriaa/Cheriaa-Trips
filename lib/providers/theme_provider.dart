import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Bonus: dark / light mode, remembered between launches.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final StorageService _storage;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    final isDark = await _storage.loadDarkMode();
    if (isDark != null) {
      _mode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }

  /// [currentlyDark] comes from the screen, because in "system" mode only the
  /// widget tree knows which brightness is really displayed.
  Future<void> toggle({required bool currentlyDark}) async {
    _mode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _storage.saveDarkMode(_mode == ThemeMode.dark);
  }
}
