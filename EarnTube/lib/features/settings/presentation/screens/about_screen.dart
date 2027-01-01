import 'package:flutter/material.dart';

class AboutScreenScreen extends StatelessWidget {
  const AboutScreenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AboutScreen')),
      body: const Center(child: Text('AboutScreen screen')),
    );
  }
}
