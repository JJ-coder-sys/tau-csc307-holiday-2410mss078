import 'package:material_ui/material_ui.dart';

/// Colours for the dark, dashboard-style student toolkit UI.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF081120);
  static const Color backgroundDeep = Color(0xFF060D19);
  static const Color surface = Color(0xFF0F1C30);
  static const Color surfaceRaised = Color(0xFF14243C);
  static const Color border = Color(0xFF203552);
  static const Color text = Color(0xFFF4F7FB);
  static const Color muted = Color(0xFF8FA3BF);
  static const Color cyan = Color(0xFF4FD1E8);
  static const Color teal = Color(0xFF35D0BA);
  static const Color green = Color(0xFF3FE08A);
  static const Color indigo = Color(0xFF7C8CFF);
  static const Color coral = Color(0xFFFF6B7A);
  static const Color amber = Color(0xFFF6C453);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
  );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.teal,
        onPrimary: const Color(0xFF03211D),
        secondary: AppColors.cyan,
        onSecondary: const Color(0xFF04212A),
        surface: AppColors.surface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.muted,
        outline: AppColors.border,
        error: AppColors.coral,
        onError: Colors.white,
      );

  return base.copyWith(
    colorScheme: scheme,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    splashColor: AppColors.cyan.withValues(alpha: 0.08),
    highlightColor: AppColors.cyan.withValues(alpha: 0.04),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceRaised,
      hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13.5),
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 13.5),
      floatingLabelStyle: const TextStyle(color: AppColors.cyan, fontSize: 13),
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.cyan, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.coral),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.coral, width: 1.4),
      ),
      errorStyle: const TextStyle(color: AppColors.coral, fontSize: 11.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: const Color(0xFF03211D),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceRaised,
      contentTextStyle: const TextStyle(color: AppColors.text, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      actionTextColor: AppColors.cyan,
    ),
  );
}
