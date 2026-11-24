import 'package:flutter/material.dart';

/// Order Tracking Page with Stepper and StreamBuilder.
class OrderTrackingPage extends StatelessWidget {
  final String orderId;
  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track Order')),
      body: const Center(child: Text('Order Tracking Page — Phase 2')),
    );
  }
}
