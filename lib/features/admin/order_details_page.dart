import 'package:flutter/material.dart';

/// Admin Order Details with status update and weight entry.
class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  const OrderDetailsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Admin Order Details Page — Phase 3'));
  }
}
