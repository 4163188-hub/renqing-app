import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Spacing (8dp rhythm) ──────────────────────────────────
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;
  static const double space2xl = 48;

  // ── Semantic color tokens ─────────────────────────────────
  static const Color sentColor = Color(0xFFFF3B30);
  static const Color receivedColor = Color(0xFF636366);

  // Sent badge: soft red background for readability
  static const Color sentBg = Color(0xFFFFEBEE);
  static const Color receivedBg = Color(0xFFF2F2F7);

  // Text hierarchy
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF6D6D72);
  static const Color textTertiary = Color(0xFFAEAEB2);

  // Surface
  static const Color background = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE5E5EA);

  // Selection / overlay
  static const Color selectedFill = Color(0xFF007AFF);

  // ── Theme ─────────────────────────────────────────────────

  static ThemeData get light {
    const seed = Color(0xFF007AFF);
    final cs = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'System',
      colorScheme: cs.copyWith(
        surface: surface,
        surfaceContainerHighest: const Color(0xFFF2F2F7),
      ),
      scaffoldBackgroundColor: background,

      // ── AppBar ──────────────────────────────────────
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: surface,
        foregroundColor: textPrimary,
      ),

      // ── Card ────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: spaceMd,
          vertical: 4,
        ),
        surfaceTintColor: Colors.transparent,
      ),

      // ── FAB ─────────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        elevation: 2,
        shape: CircleBorder(),
        backgroundColor: seed,
        foregroundColor: Colors.white,
      ),

      // ── Inputs ──────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceMd,
          vertical: 14,
        ),
        labelStyle: const TextStyle(
          fontSize: 15,
          color: textSecondary,
        ),
        hintStyle: const TextStyle(
          fontSize: 15,
          color: textTertiary,
        ),
        floatingLabelStyle: const TextStyle(color: seed),
      ),

      // ── Bottom Nav ──────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: surface,
        selectedItemColor: seed,
        unselectedItemColor: textTertiary,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),

      // ── Divider ─────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 0.5,
        space: 1,
      ),

      // ── Chips ───────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: background,
        selectedColor: seed.withValues(alpha: 0.12),
        labelStyle: const TextStyle(fontSize: 14),
        secondaryLabelStyle: const TextStyle(fontSize: 14, color: seed),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      // ── Dialog ──────────────────────────────────────
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titleTextStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),

      // ── Snackbar ────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
