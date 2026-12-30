import 'package:material_ui/material_ui.dart';

/// FUNDORA brand color palette.
abstract final class FundoraColors {
  static const Color royalPurple = Color(0xFF35205B);
  static const Color lavender = Color(0xFFA78BFA);
  static const Color coral = Color(0xFFFF8066);
  static const Color warmIvory = Color(0xFFFFF9F2);

  static const Color deepPurple = Color(0xFF261643);
  static const Color softLavender = Color(0xFFEDE9FE);
  static const Color softCoral = Color(0xFFFFEBE6);
  static const Color ink = Color(0xFF1F1435);
  static const Color mutedText = Color(0xFF5D4F78);
  static const Color outline = Color(0xFFDFD6F0);
}

/// Centralized Material 3 theme for FUNDORA.
abstract final class FundoraTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: FundoraColors.royalPurple,
      onPrimary: FundoraColors.warmIvory,
      primaryContainer: FundoraColors.lavender,
      onPrimaryContainer: FundoraColors.deepPurple,
      secondary: FundoraColors.lavender,
      onSecondary: FundoraColors.deepPurple,
      secondaryContainer: FundoraColors.softLavender,
      onSecondaryContainer: FundoraColors.royalPurple,
      tertiary: FundoraColors.coral,
      onTertiary: Colors.white,
      tertiaryContainer: FundoraColors.softCoral,
      onTertiaryContainer: FundoraColors.deepPurple,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: FundoraColors.warmIvory,
      onSurface: FundoraColors.ink,
      surfaceContainerHighest: FundoraColors.softLavender,
      onSurfaceVariant: FundoraColors.mutedText,
      outline: FundoraColors.outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FundoraColors.warmIvory,
      appBarTheme: const AppBarTheme(
        backgroundColor: FundoraColors.royalPurple,
        foregroundColor: FundoraColors.warmIvory,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: FundoraColors.outline),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FundoraColors.royalPurple,
          foregroundColor: FundoraColors.warmIvory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FundoraColors.coral,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FundoraColors.royalPurple,
          side: const BorderSide(color: FundoraColors.lavender, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FundoraColors.coral,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: FundoraColors.softLavender,
        selectedColor: FundoraColors.lavender,
        labelStyle: const TextStyle(
          color: FundoraColors.royalPurple,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: FundoraColors.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FundoraColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FundoraColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: FundoraColors.royalPurple,
            width: 1.8,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FundoraColors.coral,
        linearTrackColor: FundoraColors.softLavender,
      ),
    );
  }
}
