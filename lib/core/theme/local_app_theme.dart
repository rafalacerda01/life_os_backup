import 'package:flutter/material.dart';
import 'app_colors.dart';

ThemeData localAppTheme({
  Color background = AppColors.scaffoldBackground,
  Color surface = AppColors.cardBackground,
  Color accent = AppColors.primary,
  Color readableAccent = const Color(0xFFD9A7FF),
  Color text = AppColors.textMain,
  String? fontFamily,
  bool lightMode = false,
}) {
  final colors =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: lightMode ? Brightness.light : Brightness.dark,
      ).copyWith(
        primary: accent,
        onPrimary: Colors.black,
        secondary: readableAccent,
        surface: background,
        surfaceContainer: surface,
        surfaceContainerHigh: surface,
        onSurface: text,
        onSurfaceVariant: text.withValues(alpha: .74),
        outlineVariant: text.withValues(alpha: .16),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: colors.outlineVariant),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontSize: 21,
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        color: text,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    dialogTheme: DialogThemeData(backgroundColor: surface, shape: shape),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: readableAccent),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: accent.withValues(alpha: .22),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
  );
}
