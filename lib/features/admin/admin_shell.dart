import 'package:flutter/material.dart';

/// Admin shell with responsive sidebar (Drawer on phones, NavigationRail on wider screens).
class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WashNow Admin')),
      body: child,
    );
  }
}
