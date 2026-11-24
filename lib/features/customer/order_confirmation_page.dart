import 'package:flutter/material.dart';

/// Order Confirmation Page with Lottie animation and order summary.
class OrderConfirmationPage extends StatelessWidget {
  final String orderId;
  const OrderConfirmationPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: const Center(child: Text('Order Confirmation Page — Phase 2')),
    );
  }
}
