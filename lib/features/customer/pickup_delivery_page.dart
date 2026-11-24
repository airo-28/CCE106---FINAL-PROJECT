import 'package:flutter/material.dart';

/// Pickup & Delivery Page: step 2 of booking flow.
class PickupDeliveryPage extends StatelessWidget {
  const PickupDeliveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup & Delivery')),
      body: const Center(child: Text('Pickup & Delivery Page — Phase 2')),
    );
  }
}
