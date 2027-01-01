// Search history store implementation; existing project logic preserved.
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryStore {
  static const _key = 'search_history';
  static const _limit = 12;

  static Future<List<String>> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key) ?? const [];
  }

  static Future<void> add(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    final existing = preferences.getStringList(_key) ?? <String>[];
    final updated = [
      normalized,
      ...existing.where(
        (entry) => entry.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(_limit).toList();
    await preferences.setStringList(_key, updated);
  }

  static Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key);
  }
}
