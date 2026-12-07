import 'package:flutter/material.dart';

import '../../enum/app_theme_mode.dart';

/// `AppThemeMode` → Flutter 的 [ThemeMode]。
ThemeMode themeModeOf(AppThemeMode mode) {
  return switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}
