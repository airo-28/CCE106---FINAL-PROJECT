import 'package:flutter/material.dart';

/// Customer Home Page (Dashboard) with active order, services, and nav bar.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WashNow')),
      body: const Center(child: Text('Home Page — Phase 2')),
    );
  }
}
