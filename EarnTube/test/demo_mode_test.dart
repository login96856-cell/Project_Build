import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:earntube/features/legacy/services/api_service.dart';
import 'package:earntube/features/legacy/services/auth_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ApiService.isDemoMode = false;
    ApiService.clearToken();
  });

  test(
    'demo session persists locally and loads the demo profile offline',
    () async {
      await AuthStorage.writeDemoMode();
      ApiService.isDemoMode = await AuthStorage.readDemoMode();

      final profile = await ApiService.fetchProfile();
      final feed = await ApiService.fetchFeed();

      expect(profile['name'], 'Demo User');
      expect(profile['username'], 'demouser');
      expect(profile['email'], 'demouser@email.com');
      expect(feed, isEmpty);
    },
  );
}
