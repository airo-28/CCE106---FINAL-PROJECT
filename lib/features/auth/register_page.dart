import 'package:flutter/material.dart';

/// Register Page with full form and PSGC address fields.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: const Center(child: Text('Register Page — Phase 2')),
    );
  }
}
