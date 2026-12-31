import 'package:material_ui/material_ui.dart';

/// Colours for the clean, navy-and-teal finance dashboard UI.
class ExpenseColors {
  ExpenseColors._();

  static const Color navy = Color(0xFF0A2146);
  static const Color navyDeep = Color(0xFF071A3A);
  static const Color teal = Color(0xFF46A99B);
  static const Color tealDark = Color(0xFF2F8F82);
  static const Color orange = Color(0xFFE08A1E);
  static const Color blue = Color(0xFF3E8FD6);
  static const Color sky = Color(0xFF4FC3F7);
  static const Color yellow = Color(0xFFF3C64E);
  static const Color green = Color(0xFF2FAE6B);
  static const Color red = Color(0xFFE05C5C);
  static const Color background = Color(0xFFF6F8FB);
  static const Color card = Colors.white;
  static const Color ink = Color(0xFF111827);
  static const Color muted = Color(0xFF7B8794);
  static const Color line = Color(0xFFE6ECF2);
}

ThemeData buildExpenseTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: ExpenseColors.background,
  );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: ExpenseColors.tealDark,
        brightness: Brightness.light,
      ).copyWith(
        primary: ExpenseColors.tealDark,
        onPrimary: Colors.white,
        secondary: ExpenseColors.navy,
        onSecondary: Colors.white,
        surface: ExpenseColors.card,
        onSurface: ExpenseColors.ink,
        onSurfaceVariant: ExpenseColors.muted,
        outline: ExpenseColors.line,
        error: ExpenseColors.red,
        onError: Colors.white,
      );

  return base.copyWith(
    colorScheme: scheme,
    textTheme: base.textTheme.apply(
      bodyColor: ExpenseColors.ink,
      displayColor: ExpenseColors.ink,
    ),
    splashColor: ExpenseColors.teal.withValues(alpha: 0.08),
    highlightColor: ExpenseColors.teal.withValues(alpha: 0.04),
    appBarTheme: const AppBarTheme(
      backgroundColor: ExpenseColors.background,
      foregroundColor: ExpenseColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: ExpenseColors.ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ExpenseColors.card,
      hintStyle: const TextStyle(color: ExpenseColors.muted, fontSize: 13.5),
      labelStyle: const TextStyle(color: ExpenseColors.muted, fontSize: 13.5),
      floatingLabelStyle: const TextStyle(
        color: ExpenseColors.tealDark,
        fontSize: 13,
      ),
      prefixIconColor: ExpenseColors.muted,
      suffixIconColor: ExpenseColors.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ExpenseColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ExpenseColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ExpenseColors.tealDark, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ExpenseColors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: ExpenseColors.red, width: 1.5),
      ),
      errorStyle: const TextStyle(color: ExpenseColors.red, fontSize: 11.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ExpenseColors.tealDark,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ExpenseColors.navy,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      actionTextColor: ExpenseColors.yellow,
    ),
  );
}
