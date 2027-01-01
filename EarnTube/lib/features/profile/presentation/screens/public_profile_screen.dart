import 'package:flutter/material.dart';

class PublicProfileScreenScreen extends StatelessWidget {
  const PublicProfileScreenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PublicProfileScreen')),
      body: const Center(child: Text('PublicProfileScreen screen')),
    );
  }
}
