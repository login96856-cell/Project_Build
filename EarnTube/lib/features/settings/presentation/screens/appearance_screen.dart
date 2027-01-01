import 'package:flutter/material.dart';

class AppearanceScreenScreen extends StatelessWidget {
  const AppearanceScreenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AppearanceScreen')),
      body: const Center(child: Text('AppearanceScreen screen')),
    );
  }
}
