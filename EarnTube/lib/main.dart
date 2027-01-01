// dart, flutter, lib/main.dart, target: android/ios client for laravel-backed video app
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'features/legacy/screens/home_screen.dart';
import 'features/legacy/screens/shorts_screen.dart';
import 'features/legacy/screens/create_screen.dart';
import 'features/legacy/screens/earn_screen.dart';
import 'features/legacy/screens/login_screen.dart';
import 'features/legacy/screens/profile_screen.dart';
import 'features/legacy/screens/splash_screen.dart';
import 'features/legacy/services/api_service.dart';
import 'features/legacy/services/auth_storage.dart';
import 'features/legacy/theme/app_theme.dart';
import 'features/legacy/widgets/speed_dial_fab.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeModeStore.load();
  runApp(const ProviderScope(child: EarnTube()));
}

class EarnTube extends StatefulWidget {
  const EarnTube({super.key});

  @override
  State<EarnTube> createState() => _EarnTubeState();
}

class _EarnTubeState extends State<EarnTube> {
  bool _handlingSessionExpiry = false;

  @override
  void initState() {
    super.initState();
    ApiService.sessionExpired.addListener(_onSessionExpired);
  }

  @override
  void dispose() {
    ApiService.sessionExpired.removeListener(_onSessionExpired);
    super.dispose();
  }

  // Any 401 from anywhere in the app (feed, shorts, upload, earnings, profile)
  // drops the user straight to the login screen instead of leaving a stale
  // session sitting on a protected screen showing fetch errors forever.
  Future<void> _onSessionExpired() async {
    if (_handlingSessionExpiry) return;
    _handlingSessionExpiry = true;
    try {
      await AuthStorage.clearToken();
      rootNavigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } finally {
      _handlingSessionExpiry = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeModeStore.mode,
      builder: (context, mode, _) => MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'EarnTube',
        debugShowCheckedModeBanner: false,
        theme: EarnTubeTheme.light(),
        darkTheme: EarnTubeTheme.dark(),
        themeMode: mode,
        home: const SplashScreen(),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  bool _dialOpen = false;
  final Set<int> _visitedTabs = {0};

  List<Widget> get _screens => [
        const HomeScreen(),
        _visitedTabs.contains(1)
            ? ShortsScreen(isActive: _index == 1)
            : const SizedBox.shrink(),
        _visitedTabs.contains(3) ? const EarnScreen() : const SizedBox.shrink(),
        _visitedTabs.contains(4) ? const ProfileScreen() : const SizedBox.shrink(),
      ];

  void _onTap(int i) {
    if (i == 2) {
      setState(() => _dialOpen = !_dialOpen);
      return;
    }
    setState(() {
      _index = i;
      _visitedTabs.add(i);
      _dialOpen = false;
    });
  }

  Future<void> _pickAndUpload({required bool isShort}) async {
    try {
      final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => UploadScreen(
            videoFile: File(picked.path),
            isShort: isShort,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select a video: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _index > 2 ? _index - 1 : _index,
            children: _screens,
          ),
          SpeedDialFab(
            open: _dialOpen,
            onToggle: (v) => setState(() => _dialOpen = v),
            actions: [
              SpeedDialAction(
                icon: Icons.video_call_outlined,
                label: 'Upload video',
                onTap: () => _pickAndUpload(isShort: false),
              ),
              SpeedDialAction(
                icon: Icons.bolt_outlined,
                label: 'Upload short',
                onTap: () => _pickAndUpload(isShort: true),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _dialOpen ? 2 : _index,
        onDestinationSelected: _onTap,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle),
            label: 'Shorts',
          ),
          NavigationDestination(
            icon: AnimatedRotation(
              turns: _dialOpen ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add_circle_outline),
            ),
            selectedIcon: const Icon(Icons.add_circle),
            label: 'Create',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Earning',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'You',
          ),
        ],
      ),
    );
  }
}
