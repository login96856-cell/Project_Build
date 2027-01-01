// dart, flutter, lib/screens/splash_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_dialogs.dart';
import 'login_screen.dart';
import '../../../main.dart';

class SplashScreen extends StatefulWidget {
  final Future<bool> Function()? internetCheck;

  const SplashScreen({super.key, this.internetCheck});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _error;
  late final Future<void> _minimumSplash;

  @override
  void initState() {
    super.initState();
    _minimumSplash = Future<void>.delayed(
      const Duration(milliseconds: 3650),
    );
    _bootstrap();
  }

  Future<void> _replaceAfterSplash(Widget screen) async {
    await _minimumSplash;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Future<void> _bootstrap() async {
    try {
      if (!await _hasInternet()) {
        await _minimumSplash;
        await _waitForInternet();
      }
      if (!mounted) return;
      if (await AuthStorage.readDemoMode()) {
        ApiService.isDemoMode = true;
        await _replaceAfterSplash(const RootShell());
        return;
      }
      final token = await AuthStorage.readToken();
      if (token != null && token.isNotEmpty) {
        ApiService.setToken(token);
        if (ApiService.isConfigured) {
          try {
            await ApiService.fetchProfile();
          } on ApiException catch (error) {
            if (error.statusCode == 401) {
              await AuthStorage.clearToken();
              ApiService.clearToken();
              await _replaceAfterSplash(const LoginScreen());
              return;
            }
          }
          on SocketException {
            await _waitForInternet();
          } on TimeoutException {
            if (!await _hasInternet()) await _waitForInternet();
          } on http.ClientException {
            await _waitForInternet();
          } on FormatException {
            // The profile screen will show the API response error and allow retry.
          } on StateError {
            // API configuration errors are shown by the API-backed screens.
          }
        }
        await _replaceAfterSplash(const RootShell());
      } else {
        await _replaceAfterSplash(const LoginScreen());
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
        await showAppErrorDialog(context, error.toString());
      }
    }
  }

  Future<bool> _hasInternet() async {
    final internetCheck = widget.internetCheck;
    if (internetCheck != null) return internetCheck();
    Socket? socket;
    try {
      socket = await Socket.connect(
        'example.com',
        443,
        timeout: const Duration(seconds: 3),
      );
      return true;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } finally {
      socket?.destroy();
    }
  }

  Future<void> _waitForInternet() async {
    while (mounted && !await _hasInternet()) {
      var checking = false;
      var dialogOpen = true;
      final dialog = showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('No Internet Connection'),
          content: const Text('Connect to the internet to continue.'),
          actions: [
            TextButton(
              onPressed: () {
                dialogOpen = false;
                Navigator.of(dialogContext).pop();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      final monitor = Timer.periodic(const Duration(seconds: 2), (timer) async {
        if (checking || !dialogOpen || !mounted) return;
        checking = true;
        try {
          if (await _hasInternet() && mounted && dialogOpen) {
            dialogOpen = false;
            timer.cancel();
            Navigator.of(context, rootNavigator: true).pop();
          }
        } finally {
          checking = false;
        }
      });
      await dialog;
      monitor.cancel();
    }
  }

  Future<void> _clearSessionAndContinue() async {
    try {
      await AuthStorage.clearToken();
      ApiService.clearToken();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
        await showAppErrorDialog(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _error == null
            ? const _AnimatedEarnTubeMark()
            : Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(width: 200),
                    const SizedBox(height: 20),
                    const Text('Could not restore your session.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _bootstrap, child: const Text('Retry')),
                    TextButton(
                      onPressed: _clearSessionAndContinue,
                      child: const Text('Clear saved session and continue'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _AnimatedEarnTubeMark extends StatefulWidget {
  const _AnimatedEarnTubeMark();

  @override
  State<_AnimatedEarnTubeMark> createState() => _AnimatedEarnTubeMarkState();
}

class _AnimatedEarnTubeMarkState extends State<_AnimatedEarnTubeMark>
    with SingleTickerProviderStateMixin {
  static const _characterWidths = [19.5, 17.5, 12.5, 18.5, 19.0, 18.5, 18.5, 17.5];
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3650),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _bounceDrop(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 1;
    if (t < 0.64) return Curves.easeInCubic.transform(t / 0.64);
    if (t < 0.84) {
      return 1 - math.sin(((t - 0.64) / 0.20) * math.pi) * 0.15;
    }
    return 1 + math.sin(((t - 0.84) / 0.16) * math.pi) * 0.04;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const logoSize = 54.0;
    const spacing = 12.0;
    const fontSize = 32.0;
    const startX = 20.0;
    const centerY = 90.0;
    final textStartX = startX + logoSize + spacing;
    final totalWidth = logoSize +
        spacing +
        _characterWidths.fold<double>(0, (sum, width) => sum + width);
    var letterX = textStartX;
    final letterPositions = <double>[];
    for (final width in _characterWidths) {
      letterPositions.add(letterX);
      letterX += width;
    }

    return SizedBox(
      width: totalWidth + 40,
      height: 180,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final logoLocal = (t / 0.36).clamp(0.0, 1.0).toDouble();
          final logoY = -220 * (1 - _bounceDrop(logoLocal));
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: startX,
                top: centerY - logoSize / 2 + logoY,
                child: Opacity(
                  opacity: (logoLocal / 0.12).clamp(0.0, 1.0).toDouble(),
                  child: Container(
                    width: logoSize,
                    height: logoSize,
                    child: Image.asset(
                      'assets/images/icon_square.png',
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              for (var index = 0; index < 'EarnTube'.length; index++)
                Builder(
                  builder: (context) {
                    final local = ((t - (0.18 + index * 0.065)) / 0.38)
                        .clamp(0.0, 1.0)
                        .toDouble();
                    final y = -220 * (1 - _bounceDrop(local));
                    return Positioned(
                      left: letterPositions[index],
                      top: centerY - fontSize * 0.62 + y,
                      child: Opacity(
                        opacity: (local / 0.14).clamp(0.0, 1.0).toDouble(),
                        child: Text(
                          'EarnTube'[index],
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w900,
                            color: index < 4
                                ? (isDark
                                    ? const Color(0xFFF5B041)
                                    : const Color(0xFFD48806))
                                : const Color(0xFFE51C23),
                            height: 1,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
