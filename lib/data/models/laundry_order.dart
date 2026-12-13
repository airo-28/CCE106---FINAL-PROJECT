import 'app_user.dart';

/// A laundry order placed by a customer or walk-in.
class LaundryOrder {
  final String id;
  final String orderNo;
  final String customerId;
  final String customerName;
  final String customerMobile;
  final String? serviceId;
  final String serviceName;
  final double serviceRate;
  final String serviceUnit;
  final double estimatedQuantity;
  final double? finalQuantity;
  final String specialInstructions;
  final PickupMethod pickupMethod;
  final ReturnMethod returnMethod;
  final DateTime scheduledAt;
  final Address? address;
  final double deliveryFee;
  final PaymentMethod paymentMethod;
  final bool isPaid;
  final OrderStatus status;
  final Map<OrderStatus, DateTime> statusHistory;
  final DateTime createdAt;
  final bool isWalkIn;
  final bool inventoryDeducted;

  const LaundryOrder({
    required this.id,
    required this.orderNo,
    required this.customerId,
    required this.customerName,
    required this.customerMobile,
    this.serviceId,
    required this.serviceName,
    required this.serviceRate,
    required this.serviceUnit,
    required this.estimatedQuantity,
    this.finalQuantity,
    this.specialInstructions = '',
    required this.pickupMethod,
    required this.returnMethod,
    required this.scheduledAt,
    this.address,
    required this.deliveryFee,
    required this.paymentMethod,
    this.isPaid = false,
    required this.status,
    required this.statusHistory,
    required this.createdAt,
    this.isWalkIn = false,
    this.inventoryDeducted = false,
  });

  /// Uses final quantity if available, otherwise estimated.
  double get effectiveQuantity => finalQuantity ?? estimatedQuantity;

  double get subtotal => serviceRate * effectiveQuantity;
  double get total => subtotal + deliveryFee;

  /// Whether this order uses estimated (not yet weighed) totals.
  bool get isEstimated => finalQuantity == null;

  /// Whether the order is still active (not completed).
  bool get isActive => status != OrderStatus.completed;

  LaundryOrder copyWith({
    String? id,
    String? orderNo,
    String? customerId,
    String? customerName,
    String? customerMobile,
    String? Function()? serviceId,
    String? serviceName,
    double? serviceRate,
    String? serviceUnit,
    double? estimatedQuantity,
    double? Function()? finalQuantity,
    String? specialInstructions,
    PickupMethod? pickupMethod,
    ReturnMethod? returnMethod,
    DateTime? scheduledAt,
    Address? Function()? address,
    double? deliveryFee,
    PaymentMethod? paymentMethod,
    bool? isPaid,
    OrderStatus? status,
    Map<OrderStatus, DateTime>? statusHistory,
    DateTime? createdAt,
    bool? isWalkIn,
    bool? inventoryDeducted,
  }) {
    return LaundryOrder(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerMobile: customerMobile ?? this.customerMobile,
      serviceId: serviceId != null ? serviceId() : this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      serviceRate: serviceRate ?? this.serviceRate,
      serviceUnit: serviceUnit ?? this.serviceUnit,
      estimatedQuantity: estimatedQuantity ?? this.estimatedQuantity,
      finalQuantity:
          finalQuantity != null ? finalQuantity() : this.finalQuantity,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      pickupMethod: pickupMethod ?? this.pickupMethod,
      returnMethod: returnMethod ?? this.returnMethod,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      address: address != null ? address() : this.address,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      createdAt: createdAt ?? this.createdAt,
      isWalkIn: isWalkIn ?? this.isWalkIn,
      inventoryDeducted: inventoryDeducted ?? this.inventoryDeducted,
    );
  }
}

enum PickupMethod { homePickup, dropOffAtShop }

enum ReturnMethod { delivery, shopPickup }

enum PaymentMethod { gcash, cash }

enum OrderStatus {
  orderPlaced,
  pickedUp,
  washing,
  readyForDelivery,
  completed;

  String get label {
    switch (this) {
      case OrderStatus.orderPlaced:
        return 'Order Placed';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.washing:
        return 'Washing';
      case OrderStatus.readyForDelivery:
        return 'Ready for Delivery';
      case OrderStatus.completed:
        return 'Completed';
    }
  }

  /// Returns the next status, or null if already completed.
  OrderStatus? get next {
    final values = OrderStatus.values;
    final idx = values.indexOf(this);
    if (idx >= values.length - 1) return null;
    return values[idx + 1];
  }

  int get stepIndex => OrderStatus.values.indexOf(this);
}
