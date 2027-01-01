// dart, flutter, lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../data/datasources/remote/api_service.dart';
import '../../../../data/datasources/local/auth_storage.dart';
import 'login_screen.dart';
import '../../../../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final token = await AuthStorage.readToken();
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      if (token != null && token.isNotEmpty) {
        ApiService.setToken(token);
        if (ApiService.isConfigured) {
          try {
            await ApiService.fetchProfile();
          } on ApiException catch (error) {
            if (error.statusCode == 401) {
              await AuthStorage.clearToken();
              ApiService.clearToken();
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
              return;
            }
          }
          on SocketException {
            // Keep the saved session so the app can retry when connectivity returns.
          } on TimeoutException {
            // Keep the saved session so the app can retry when connectivity returns.
          } on http.ClientException {
            // Keep the saved session so the app can retry when connectivity returns.
          } on FormatException {
            // The profile screen will show the API response error and allow retry.
          } on StateError {
            // API configuration errors are shown by the API-backed screens.
          }
        }
        if (!mounted) return;
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RootShell()));
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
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
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _error == null
            ? Image.asset('assets/images/logo_wordmark.png', width: 240)
            : Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/logo_wordmark.png', width: 200),
                    const SizedBox(height: 20),
                    const Text('Could not restore your session.', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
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
