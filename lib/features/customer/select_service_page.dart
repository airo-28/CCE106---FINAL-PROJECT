import 'package:flutter/material.dart';

/// Select Service Page: step 1 of booking flow.
class SelectServicePage extends StatelessWidget {
  const SelectServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Service')),
      body: const Center(child: Text('Select Service Page — Phase 2')),
    );
  }
}
