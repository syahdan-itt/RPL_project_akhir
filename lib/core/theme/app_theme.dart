import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const primary = Color(0xff1b5e3b);
  static const secondary = Color(0xff536359);
  static const background = Color(0xfff7f8f4);
  static const surface = Color(0xffffffff);
  static const textPrimary = Color(0xff18251d);
  static const textSecondary = Color(0xff536359);
  static const border = Color(0xffdde4dc);
  static const successSurface = Color(0xffe1f2e7);
  static const warning = Color(0xffe9b949);
  static const error = Color(0xffb42318);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      secondary: secondary,
      surface: surface,
      error: error,
      onPrimary: surface,
      onSurface: textPrimary,
    ),
    scaffoldBackgroundColor: background,
    textTheme: ThemeData.light().textTheme.apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    ),
    dividerTheme: const DividerThemeData(color: border),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        backgroundColor: primary,
        foregroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    useMaterial3: true,
  );
}
