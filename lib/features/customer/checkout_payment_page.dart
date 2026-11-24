import 'package:flutter/material.dart';

/// Checkout & Payment Page: step 3 of booking flow.
class CheckoutPaymentPage extends StatelessWidget {
  const CheckoutPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Payment')),
      body: const Center(child: Text('Checkout & Payment Page — Phase 2')),
    );
  }
}
