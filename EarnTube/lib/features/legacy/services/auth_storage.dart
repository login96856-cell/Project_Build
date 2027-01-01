// dart, flutter, lib/services/auth_storage.dart
// Token persistence via shared_preferences (no custom native/Kotlin storage).
// Trade-off: this is plain, unencrypted on-disk storage, same tier SharedPreferences
// already gives every other value in this app (theme, search history). The previous
// Keystore-backed implementation was AES-GCM encrypted at rest; that guarantee is
// gone now that the native MethodChannel is removed. Anyone who needs encryption
// back has to add flutter_secure_storage to pubspec.yaml themselves.
import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const _tokenKey = 'auth_token';
  static const _demoModeKey = 'demo_mode';

  static Future<String?> readToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_tokenKey);
  }

  static Future<bool> readDemoMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_demoModeKey) ?? false;
  }

  static Future<void> writeToken(String token) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_demoModeKey);
    final saved = await preferences.setString(_tokenKey, token);
    if (!saved) throw StateError('Could not save the session token.');
  }

  static Future<void> writeDemoMode() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    final saved = await preferences.setBool(_demoModeKey, true);
    if (!saved) throw StateError('Could not save the demo session.');
  }

  static Future<void> clearToken() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove(_demoModeKey);
  }
}
