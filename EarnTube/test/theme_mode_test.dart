import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:earntube/features/legacy/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('theme mode defaults to system and saves a selected mode', () async {
    await ThemeModeStore.load();
    expect(ThemeModeStore.mode.value, ThemeMode.system);

    await ThemeModeStore.set(ThemeMode.dark);
    expect(ThemeModeStore.mode.value, ThemeMode.dark);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme_mode'), 'dark');

    await ThemeModeStore.set(ThemeMode.system);
  });
}
