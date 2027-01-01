import 'package:flutter/material.dart';

class PreferencesScreenScreen extends StatelessWidget {
  const PreferencesScreenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PreferencesScreen')),
      body: const Center(child: Text('PreferencesScreen screen')),
    );
  }
}
