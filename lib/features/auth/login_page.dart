import 'package:flutter/material.dart';

/// Login Page with Form, email/password fields, demo accounts tile.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WashNow')),
      body: const Center(child: Text('Login Page — Phase 2')),
    );
  }
}
