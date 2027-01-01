// dart, flutter, lib/theme/app_theme.dart, target: single theme source for light+dark EarnTube UI
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Brand accent used everywhere regardless of theme mode.
class EarnTubeBrand {
  static const Color red = Color(0xFFEB1C24);
  static const Color redDark = Color(0xFFE61922);
  static const Color gradientTop = Color(0xFFF41E27);
  static const Color gradientBottom = Color(0xFFDC141D);
  static const Color gold = Color(0xFFFFD54F);
  static const Color orange = Color(0xFFF57C00);
  static const List<Color> markGradient = [
    Color(0xFFFF5252),
    Color(0xFFD50000),
    Color(0xFF2E7D32),
  ];
  static const List<Color> buttonGradient = [gradientTop, gradientBottom];
}

/// Semantic colors that differ between light and dark, read via
/// `context.earnColors` instead of duplicating hex values per-screen.
class EarnTubeColors extends ThemeExtension<EarnTubeColors> {
  final Color scaffoldBg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color chipBg;
  final Color shadow;

  const EarnTubeColors({
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.chipBg,
    required this.shadow,
  });

  static const light = EarnTubeColors(
    scaffoldBg: Color(0xFFF8F9FB),
    surface: Colors.white,
    surfaceAlt: Color(0xFFF8F9FB),
    border: Color(0xFFE2E6EE),
    textPrimary: Color(0xFF121826),
    textSecondary: Color(0xFF6B7280),
    chipBg: Color(0xFFF2F3F5),
    shadow: Colors.black,
  );

  static const dark = EarnTubeColors(
    scaffoldBg: Color(0xFF0E0E10),
    surface: Color(0xFF1B1C1F),
    surfaceAlt: Color(0xFF17181B),
    border: Color(0xFF2C2E33),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF8E929B),
    chipBg: Color(0xFF1F2024),
    shadow: Colors.black,
  );

  @override
  EarnTubeColors copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? chipBg,
    Color? shadow,
  }) =>
      EarnTubeColors(
        scaffoldBg: scaffoldBg ?? this.scaffoldBg,
        surface: surface ?? this.surface,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
        border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        chipBg: chipBg ?? this.chipBg,
        shadow: shadow ?? this.shadow,
      );

  @override
  EarnTubeColors lerp(ThemeExtension<EarnTubeColors>? other, double t) {
    if (other is! EarnTubeColors) return this;
    return EarnTubeColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension EarnTubeColorsX on BuildContext {
  EarnTubeColors get earnColors =>
      Theme.of(this).extension<EarnTubeColors>() ?? EarnTubeColors.light;
}

class EarnTubeTheme {
  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final tokens = isDark ? EarnTubeColors.dark : EarnTubeColors.light;
    final primary = isDark ? EarnTubeBrand.redDark : EarnTubeBrand.red;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      secondary: EarnTubeBrand.orange,
      onSecondary: Colors.white,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      error: const Color(0xFFCF6679),
    );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: tokens.scaffoldBg,
      colorScheme: colorScheme,
      cardColor: tokens.surfaceAlt,
      dividerColor: tokens.border,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.scaffoldBg,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: tokens.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: tokens.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: Colors.transparent,
        labelTextStyle: MaterialStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(MaterialState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(MaterialState.selected) ? primary : tokens.textSecondary,
          ),
        ),
        iconTheme: MaterialStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(MaterialState.selected) ? primary : tokens.textSecondary,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        hintStyle: TextStyle(color: tokens.textSecondary, fontWeight: FontWeight.w400),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.chipBg,
        selectedColor: primary,
        labelStyle: TextStyle(color: tokens.textPrimary, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
    );
  }
}

class ThemeModeStore {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);
  static const _preferenceKey = 'theme_mode';

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    mode.value = switch (preferences.getString(_preferenceKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> set(ThemeMode value) async {
    mode.value = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _preferenceKey,
      switch (value) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
  }
}
