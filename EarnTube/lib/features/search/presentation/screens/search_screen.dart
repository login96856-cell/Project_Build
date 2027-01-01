import 'package:flutter/material.dart';

class SearchScreenScreen extends StatelessWidget {
  const SearchScreenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SearchScreen')),
      body: const Center(child: Text('SearchScreen screen')),
    );
  }
}
