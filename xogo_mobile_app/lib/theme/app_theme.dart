import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Ability Arcade's colours, the same values as the website's theme.css, each
/// with its light and dark form. Screens use these, never a literal colour, so
/// the whole app follows one palette and the system's light or dark mode.
class AaColors {
  AaColors._();

  /// The brand navy, also the app icon's background.
  static const Color navy = Color(0xFF0D2C4C);
  static const Color gold = Color(0xFFFDC217);

  /// Buttons, links, the selected tab.
  static const CupertinoDynamicColor accent = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0B4F9E),
    darkColor: Color(0xFF7AB8F5),
  );

  /// The page behind grouped sections.
  static const CupertinoDynamicColor canvas = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF3F6FA),
    darkColor: Color(0xFF0B131C),
  );

  /// A section, card or sheet on the canvas.
  static const CupertinoDynamicColor surface = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFFFFFFF),
    darkColor: Color(0xFF1C2733),
  );

  static const CupertinoDynamicColor label = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF0D2C4C),
    darkColor: Color(0xFFE8EDF3),
  );

  static const CupertinoDynamicColor secondaryLabel = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF3D536B),
    darkColor: Color(0xFFA7B3C1),
  );

  static const CupertinoDynamicColor separator = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFD5DDE6),
    darkColor: Color(0xFF2A3644),
  );

  static const CupertinoDynamicColor success = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF00563F),
    darkColor: Color(0xFF5FD7B4),
  );

  static const CupertinoDynamicColor warning = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF6F5300),
    darkColor: Color(0xFFE8C867),
  );

  static const CupertinoDynamicColor danger = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFB42525),
    darkColor: Color(0xFFF3A3A3),
  );

  /// A pale wash of the accent, behind icons and secondary buttons.
  static const CupertinoDynamicColor accentTint = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFE7F0FB),
    darkColor: Color(0xFF243A55),
  );
}

/// The app's one theme, for Material and Cupertino widgets alike: the system
/// font (San Francisco on iOS), iOS page transitions, the brand palette.
class AaTheme {
  AaTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    Color resolve(CupertinoDynamicColor c) =>
        brightness == Brightness.dark ? c.darkColor : c.color;
    final Color accent = resolve(AaColors.accent);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AaColors.navy,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: brightness == Brightness.dark ? AaColors.navy : Colors.white,
      surface: resolve(AaColors.surface),
      onSurface: resolve(AaColors.label),
      error: resolve(AaColors.danger),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: resolve(AaColors.canvas),
      dividerColor: resolve(AaColors.separator),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      }),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: accent,
        scaffoldBackgroundColor: resolve(AaColors.canvas),
        barBackgroundColor: resolve(AaColors.canvas).withValues(alpha: 0.92),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(44, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(44, 50),
          side: BorderSide(color: resolve(AaColors.separator)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(fontSize: 17),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: resolve(AaColors.surface),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: resolve(AaColors.separator)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: resolve(AaColors.separator)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
    );
  }
}
