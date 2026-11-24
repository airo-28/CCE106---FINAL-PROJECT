import 'package:flutter/material.dart';

/// Order History Page with Active/Past tabs and Reorder.
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: const Center(child: Text('Order History Page — Phase 2')),
    );
  }
}
