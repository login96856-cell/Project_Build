import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earntube/features/legacy/providers/profile_provider.dart';
import 'package:earntube/features/legacy/services/api_service.dart';

void main() {
  test('profile provider loads and refreshes demo profile data', () async {
    ApiService.isDemoMode = true;
    final container = ProviderContainer();
    final subscription = container.listen(profileProvider, (_, __) {});
    addTearDown(() {
      subscription.close();
      container.dispose();
      ApiService.isDemoMode = false;
    });

    final profile = await container.read(profileProvider.future);
    expect(profile['username'], 'demouser');

    await container.read(profileProvider.notifier).refresh();
    expect(container.read(profileProvider).valueOrNull, profile);
  });
}
