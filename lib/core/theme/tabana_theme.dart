import 'package:flutter/material.dart';
import 'tabana_colors.dart';
import 'tabana_spacing.dart';
import 'tabana_typography.dart';

/// Konfigurasi `ThemeData` Flutter untuk Tabana
abstract final class TabanaTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: TabanaTypography.fontFamily,
      scaffoldBackgroundColor: TabanaColors.neutralBackground,
      colorScheme: const ColorScheme.light(
        primary: TabanaColors.brandPrimary,
        onPrimary: Colors.white,
        primaryContainer: TabanaColors.brandSoft,
        onPrimaryContainer: TabanaColors.brandDarkText,
        secondary: TabanaColors.infoPrimary,
        onSecondary: Colors.white,
        error: TabanaColors.priorityCritical,
        onError: Colors.white,
        surface: TabanaColors.neutralSurface,
        onSurface: TabanaColors.neutralText,
        outline: TabanaColors.neutralBorder,
      ),
      dividerTheme: const DividerThemeData(
        color: TabanaColors.neutralBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: const CardThemeData(
        color: TabanaColors.neutralSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: TabanaRadius.borderCard,
          side: BorderSide(color: TabanaColors.neutralBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: TabanaColors.neutralSurface,
        foregroundColor: TabanaColors.neutralText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}
