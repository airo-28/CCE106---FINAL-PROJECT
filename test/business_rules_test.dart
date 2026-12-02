import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/services/business_rules.dart';

void main() {
  group('Price Estimate & Calculation Tests', () {
    test('Subtotal is rate multiplied by quantity', () {
      expect(BusinessRules.subtotal(50.0, 5.0), 250.0);
      expect(BusinessRules.subtotal(70.0, 3.5), 245.0);
      expect(BusinessRules.subtotal(150.0, 2.0), 300.0);
    });

    test('Delivery fee is added only when return method is delivery', () {
      expect(BusinessRules.deliveryFee(ReturnMethod.delivery), 30.0);
      expect(BusinessRules.deliveryFee(ReturnMethod.shopPickup), 0.0);
    });

    test('Total calculation with delivery fee and self-pickup', () {
      // 5kg at 50/kg with delivery
      expect(BusinessRules.total(50.0, 5.0, ReturnMethod.delivery), 280.0);
      // 5kg at 50/kg with shop pickup
      expect(BusinessRules.total(50.0, 5.0, ReturnMethod.shopPickup), 250.0);
    });

    test('LaundryOrder effective quantity and total recalculation with final quantity', () {
      final now = DateTime.now();
      final order = LaundryOrder(
        id: 'test-1',
        orderNo: 'WN-9999',
        customerId: 'c-1',
        customerName: 'Test Customer',
        customerMobile: '09171234567',
        serviceName: 'Wash and Fold',
        serviceRate: 50.0,
        serviceUnit: 'kg',
        estimatedQuantity: 4.0,
        pickupMethod: PickupMethod.homePickup,
        returnMethod: ReturnMethod.delivery,
        scheduledAt: now,
        deliveryFee: 30.0,
        paymentMethod: PaymentMethod.gcash,
        status: OrderStatus.orderPlaced,
        statusHistory: {OrderStatus.orderPlaced: now},
        createdAt: now,
      );

      // Initially estimated: 4kg * 50 = 200 + 30 = 230
      expect(order.isEstimated, isTrue);
      expect(order.effectiveQuantity, 4.0);
      expect(order.subtotal, 200.0);
      expect(order.total, 230.0);

      // After shop weighing to 5.2kg: 5.2kg * 50 = 260 + 30 = 290
      final weighed = order.copyWith(finalQuantity: () => 5.2);
      expect(weighed.isEstimated, isFalse);
      expect(weighed.effectiveQuantity, 5.2);
      expect(weighed.subtotal, 260.0);
      expect(weighed.total, 290.0);
    });
  });

  group('Status Transition Rules', () {
    test('Status can only move forward one step at a time', () {
      expect(
        BusinessRules.canTransition(OrderStatus.orderPlaced, OrderStatus.pickedUp),
        isTrue,
      );
      expect(
        BusinessRules.canTransition(OrderStatus.pickedUp, OrderStatus.washing),
        isTrue,
      );
      expect(
        BusinessRules.canTransition(OrderStatus.washing, OrderStatus.readyForDelivery),
        isTrue,
      );
      expect(
        BusinessRules.canTransition(OrderStatus.readyForDelivery, OrderStatus.completed),
        isTrue,
      );
    });

    test('Skipping forward steps is strictly blocked', () {
      // Cannot skip directly from Order Placed to Washing
      expect(
        BusinessRules.canTransition(OrderStatus.orderPlaced, OrderStatus.washing),
        isFalse,
      );
      // Cannot skip directly from Order Placed to Completed
      expect(
        BusinessRules.canTransition(OrderStatus.orderPlaced, OrderStatus.completed),
        isFalse,
      );
      // Cannot skip from Picked Up to Completed
      expect(
        BusinessRules.canTransition(OrderStatus.pickedUp, OrderStatus.completed),
        isFalse,
      );
    });

    test('Moving backward or staying on same status is blocked', () {
      expect(
        BusinessRules.canTransition(OrderStatus.washing, OrderStatus.pickedUp),
        isFalse,
      );
      expect(
        BusinessRules.canTransition(OrderStatus.completed, OrderStatus.readyForDelivery),
        isFalse,
      );
      expect(
        BusinessRules.canTransition(OrderStatus.washing, OrderStatus.washing),
        isFalse,
      );
    });

    test('Completed order has no next status', () {
      expect(OrderStatus.completed.next, isNull);
    });
  });

  group('Schedule Validation Rules', () {
    test('Past date is rejected', () {
      final pastDate = DateTime.now().subtract(const Duration(days: 2));
      expect(BusinessRules.isDateValid(pastDate), isFalse);
      expect(BusinessRules.validateSchedule(pastDate), contains('past'));
    });

    test('Past time today is rejected', () {
      // Today at 00:00 (still today, even right after midnight)
      final now = DateTime.now();
      final pastTimeToday = DateTime(now.year, now.month, now.day);
      expect(BusinessRules.isScheduleValid(pastTimeToday), isFalse);
      expect(BusinessRules.validateSchedule(pastTimeToday), contains('already passed'));
    });

    test('Valid future schedule is accepted', () {
      final futureTime = DateTime.now().add(const Duration(hours: 3));
      expect(BusinessRules.isDateValid(futureTime), isTrue);
      expect(BusinessRules.isScheduleValid(futureTime), isTrue);
      expect(BusinessRules.validateSchedule(futureTime), isNull);

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(BusinessRules.validateSchedule(tomorrow), isNull);
    });

    test('Null schedule returns required message', () {
      expect(BusinessRules.validateSchedule(null), isNotNull);
    });
  });
}
