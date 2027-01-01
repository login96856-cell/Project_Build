// dart, flutter, lib/main.dart, target: android/ios client for laravel-backed video app
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'screens/home_screen.dart';
import 'screens/shorts_screen.dart';
import 'screens/create_screen.dart';
import 'screens/earn_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';
import 'services/auth_storage.dart';
import 'theme/app_theme.dart';
import 'widgets/app_dialogs.dart';
import 'widgets/speed_dial_fab.dart';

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
        themeAnimationDuration: Duration.zero,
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
        await showAppErrorDialog(context, 'Could not select a video: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Index mapping: 0 Home, 1 Shorts, 2 Create (dial toggle, no screen),
    // 3 Earning, 4 You — the dial sits at position 2 in the nav bar but the
    // IndexedStack only has 4 real screens, so indices above it shift down by one.
    final screens = [
      const HomeScreen(),
      _visitedTabs.contains(1) ? ShortsScreen(isActive: _index == 1) : const SizedBox.shrink(),
      _visitedTabs.contains(3) ? const EarnScreen() : const SizedBox.shrink(),
      _visitedTabs.contains(4) ? const ProfileScreen() : const SizedBox.shrink(),
    ];
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _index > 2 ? _index - 1 : _index,
            children: screens,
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
      bottomNavigationBar: _SlidingNavigationBar(
        selectedIndex: _dialOpen ? 2 : _index,
        onTap: _onTap,
      ),
    );
  }
}

class _SlidingNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _SlidingNavigationBar({
    required this.selectedIndex,
    required this.onTap,
  });

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.play_circle_outline_rounded, Icons.play_circle_rounded, 'Shorts'),
    (Icons.add_rounded, Icons.close_rounded, 'Create'),
    (Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded, 'Earning'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.earnColors;
    final primary = Theme.of(context).colorScheme.primary;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: 66 + safeBottom,
      padding: EdgeInsets.fromLTRB(6, 6, 6, safeBottom),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border.withOpacity(.7))),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            alignment: Alignment(-1 + selectedIndex * .5, -.32),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOutCubic,
            child: FractionallySizedBox(
              widthFactor: .2,
              heightFactor: .66,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: primary.withOpacity(.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _navigationItem(
                    context,
                    index: i,
                    selected: selectedIndex == i,
                    primary: primary,
                    secondary: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navigationItem(
    BuildContext context, {
    required int index,
    required bool selected,
    required Color primary,
    required Color secondary,
  }) {
    final item = _items[index];
    return Semantics(
      button: true,
      selected: selected,
      label: item.$3,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: Icon(
                selected ? item.$2 : item.$1,
                key: ValueKey('$index-$selected'),
                size: 23,
                color: selected ? primary : secondary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.$3,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? primary : secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
