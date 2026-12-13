import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/models/models.dart';
import '../data/services/business_rules.dart';

class OrderDraftProvider extends ChangeNotifier {
  // Step 1: Service selection
  LaundryService? _selectedService;
  double _estimatedQuantity = 1.0;
  String _specialInstructions = '';

  // Step 2: Pickup & Delivery & Scheduling
  PickupMethod _pickupMethod = PickupMethod.homePickup;
  ReturnMethod _returnMethod = ReturnMethod.delivery;
  DateTime? _scheduledAt;
  Address? _selectedAddress;

  // Step 3: Payment
  PaymentMethod _paymentMethod = PaymentMethod.gcash;

  // Getters
  LaundryService? get selectedService => _selectedService;
  double get estimatedQuantity => _estimatedQuantity;
  String get specialInstructions => _specialInstructions;
  PickupMethod get pickupMethod => _pickupMethod;
  ReturnMethod get returnMethod => _returnMethod;
  DateTime? get scheduledAt => _scheduledAt;
  Address? get selectedAddress => _selectedAddress;
  PaymentMethod get paymentMethod => _paymentMethod;

  double get deliveryFee =>
      BusinessRules.deliveryFee(_returnMethod);

  double get subtotal {
    if (_selectedService == null) return 0.0;
    return BusinessRules.subtotal(_selectedService!.rate, _estimatedQuantity);
  }

  double get total => subtotal + deliveryFee;

  bool get needsAddress =>
      _pickupMethod == PickupMethod.homePickup ||
      _returnMethod == ReturnMethod.delivery;

  bool get isStep1Valid =>
      _selectedService != null && _estimatedQuantity > 0;

  bool get isStep2Valid {
    if (_scheduledAt == null) return false;
    if (BusinessRules.validateSchedule(_scheduledAt) != null) return false;
    if (needsAddress && _selectedAddress == null) return false;
    return true;
  }

  // Setters & Actions
  void setService(LaundryService service) {
    _selectedService = service;
    notifyListeners();
  }

  void setQuantity(double qty) {
    _estimatedQuantity = qty;
    notifyListeners();
  }

  void setSpecialInstructions(String text) {
    _specialInstructions = text;
    notifyListeners();
  }

  void setPickupMethod(PickupMethod method) {
    _pickupMethod = method;
    notifyListeners();
  }

  void setReturnMethod(ReturnMethod method) {
    _returnMethod = method;
    notifyListeners();
  }

  void setScheduledAt(DateTime dt) {
    _scheduledAt = dt;
    notifyListeners();
  }

  void setAddress(Address? addr) {
    _selectedAddress = addr;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    notifyListeners();
  }

  /// Pre-fill from an existing order for re-ordering
  void prefillFromOrder(LaundryOrder order, List<LaundryService> availableServices) {
    final matchedService = (order.serviceId != null
            ? availableServices.where((s) => s.id == order.serviceId).firstOrNull
            : null) ??
        availableServices
            .where((s) => s.name.toLowerCase() == order.serviceName.toLowerCase())
            .firstOrNull;
    if (matchedService != null) {
      _selectedService = matchedService;
    }
    _estimatedQuantity = order.estimatedQuantity;
    _specialInstructions = order.specialInstructions;
    _pickupMethod = order.pickupMethod;
    _returnMethod = order.returnMethod;
    _selectedAddress = order.address;
    _paymentMethod = order.paymentMethod;
    _scheduledAt = null; // Needs new scheduling
    notifyListeners();
  }

  /// Build final order object
  LaundryOrder buildOrder({
    required String orderNo,
    required AppUser user,
    required bool isPaid,
  }) {
    final now = DateTime.now();
    return LaundryOrder(
      id: const Uuid().v4(),
      orderNo: orderNo,
      customerId: user.id,
      customerName: user.fullName,
      customerMobile: user.mobile,
      serviceId: _selectedService?.id,
      serviceName: _selectedService?.name ?? 'Standard Laundry',
      serviceRate: _selectedService?.rate ?? 50.0,
      serviceUnit: _selectedService?.unitLabel ?? 'kg',
      estimatedQuantity: _estimatedQuantity,
      specialInstructions: _specialInstructions,
      pickupMethod: _pickupMethod,
      returnMethod: _returnMethod,
      scheduledAt: _scheduledAt ?? now,
      address: needsAddress ? _selectedAddress : null,
      deliveryFee: deliveryFee,
      paymentMethod: _paymentMethod,
      isPaid: isPaid,
      status: OrderStatus.orderPlaced,
      statusHistory: {OrderStatus.orderPlaced: now},
      createdAt: now,
      isWalkIn: false,
    );
  }

  void reset() {
    _selectedService = null;
    _estimatedQuantity = 1.0;
    _specialInstructions = '';
    _pickupMethod = PickupMethod.homePickup;
    _returnMethod = ReturnMethod.delivery;
    _scheduledAt = null;
    _selectedAddress = null;
    _paymentMethod = PaymentMethod.gcash;
    notifyListeners();
  }
}
