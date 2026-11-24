import 'package:flutter/material.dart';

/// Profile Page with user info, saved addresses, and logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(child: Text('Profile Page — Phase 2')),
    );
  }
}
