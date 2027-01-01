import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

final profileProvider =
    AsyncNotifierProvider.autoDispose<ProfileNotifier, Map<String, dynamic>>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AutoDisposeAsyncNotifier<Map<String, dynamic>> {
  bool _refreshing = false;

  @override
  Future<Map<String, dynamic>> build() => ApiService.fetchProfile();

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    final previous = state;
    try {
      final profile = await ApiService.fetchProfile();
      if (!mapEquals(previous.valueOrNull, profile)) {
        state = AsyncData(profile);
      }
    } catch (error, stackTrace) {
      if (!previous.hasValue) {
        state = AsyncError(error, stackTrace);
      }
      rethrow;
    } finally {
      _refreshing = false;
    }
  }
}
