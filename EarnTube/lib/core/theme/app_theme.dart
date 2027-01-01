// App theme implementation; existing project logic preserved.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EarnTubeTheme {
  static const Color black = Color(0xFF000000);
  static const Color surface = Color(0xFF101010);
  static const Color card = Color(0xFF181818);
  static const Color elevated = Color(0xFF222222);
  static const Color secondaryText = Color(0xFFA0A0A0);
  static const Color border = Color(0xFF292929);

  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? black : const Color(0xFFF7F7F7);
    final surfaceColor = dark ? surface : Colors.white;
    final cardColor = dark ? card : const Color(0xFFF0F0F0);
    final textColor = dark ? Colors.white : const Color(0xFF111111);
    final muted = dark ? secondaryText : const Color(0xFF666666);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: textColor,
      brightness: brightness,
    ).copyWith(
      primary: textColor,
      onPrimary: dark ? Colors.black : Colors.white,
      secondary: dark ? const Color(0xFFCCCCCC) : const Color(0xFF444444),
      onSecondary: dark ? Colors.black : Colors.white,
      surface: surfaceColor,
      onSurface: textColor,
      error: const Color(0xFFCF6679),
    );

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      cardColor: cardColor,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerColor: dark ? border : const Color(0xFFE5E5E5),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: dark ? elevated : const Color(0xFFE6E6E6),
        labelTextStyle: MaterialStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(MaterialState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(MaterialState.selected) ? textColor : muted,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark ? border : const Color(0xFFE5E5E5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: textColor),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: dark ? Colors.white : const Color(0xFF111111),
          foregroundColor: dark ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        ),
      ),
    );
  }
}

class ThemeModeStore {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.dark);
  static const _preferenceKey = 'theme_mode';

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    mode.value = preferences.getString(_preferenceKey) == 'light'
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  static Future<void> set(ThemeMode value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _preferenceKey,
      value == ThemeMode.light ? 'light' : 'dark',
    );
    mode.value = value;
  }
}
