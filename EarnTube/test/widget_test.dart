// dart, flutter test, test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:earntube/features/legacy/screens/login_screen.dart';
import 'package:earntube/features/legacy/screens/splash_screen.dart';
import 'package:earntube/features/legacy/screens/signup_screen.dart';
import 'package:earntube/features/legacy/services/api_service.dart';
import 'package:earntube/features/legacy/theme/app_theme.dart';
import 'package:earntube/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const authChannel = MethodChannel('earntube/auth_storage');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(authChannel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(authChannel, null);
  });

  testWidgets('app restores an unauthenticated session to login', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: EarnTubeTheme.light(),
          home: SplashScreen(internetCheck: () async => true),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 3650));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('offline splash waits for internet before navigating', (tester) async {
    var internetAvailable = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: EarnTubeTheme.light(),
          home: SplashScreen(
            internetCheck: () async => internetAvailable,
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 3650));
    expect(find.text('No Internet Connection'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('No Internet Connection'), findsOneWidget);

    internetAvailable = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('login social options show an unavailable dialog', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: EarnTubeTheme.light(),
        home: const LoginScreen(),
      ),
    );

    for (final label in ['Continue with Google', 'Continue with Facebook']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Unavailable'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('signup social options show an unavailable dialog', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: EarnTubeTheme.light(),
        home: Scaffold(
          body: SafeArea(child: SignupScreen(onLogin: () {})),
        ),
      ),
    );

    for (final label in ['Continue with Google', 'Continue with Facebook']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Unavailable'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('main navigation has the five required destinations', (
    tester,
  ) async {
    ApiService.isDemoMode = true;
    addTearDown(() => ApiService.isDemoMode = false);

    await tester.pumpWidget(
      MaterialApp(
        theme: EarnTubeTheme.light(),
        home: const RootShell(),
      ),
    );

    final destinations = tester
        .widgetList<NavigationDestination>(
          find.byType(NavigationDestination),
        )
        .toList();
    expect(
      destinations.map((destination) => destination.label).toList(),
      ['Home', 'Shorts', 'Create', 'Earning', 'You'],
    );

    tester
        .widget<NavigationBar>(find.byType(NavigationBar))
        .onDestinationSelected(3);
    await tester.pump();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });
}
