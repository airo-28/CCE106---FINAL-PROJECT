import 'dart:async';
import '../models/laundry_order.dart';
import '../repositories/orders_repository.dart';
import '../services/business_rules.dart';

/// In-memory mock implementation of [OrdersRepository] for tests.
class MockOrdersRepository implements OrdersRepository {
  final List<LaundryOrder> _orders = [];
  final _allController = StreamController<List<LaundryOrder>>.broadcast();
  final Map<String, StreamController<LaundryOrder?>> _orderControllers = {};
  int _orderCounter;

  MockOrdersRepository({List<LaundryOrder> initialOrders = const []})
      : _orderCounter = initialOrders.length {
    _orders.addAll(initialOrders);
    _emitAll();
  }

  void _emitAll() {
    _allController.add(List.unmodifiable(_orders));
    // Also emit to individual order watchers
    for (final ctrl in _orderControllers.entries) {
      final order = _orders.where((o) => o.id == ctrl.key).firstOrNull;
      ctrl.value.add(order);
    }
  }

  @override
  Stream<List<LaundryOrder>> watchAllOrders() async* {
    yield List.unmodifiable(_orders);
    yield* _allController.stream;
  }

  @override
  Stream<List<LaundryOrder>> watchCustomerOrders(String customerId) async* {
    yield List.unmodifiable(
      _orders.where((o) => o.customerId == customerId),
    );
    yield* _allController.stream.map(
      (orders) => orders.where((o) => o.customerId == customerId).toList(),
    );
  }

  @override
  Stream<LaundryOrder?> watchOrder(String orderId) {
    _orderControllers.putIfAbsent(
      orderId,
      () => StreamController<LaundryOrder?>.broadcast(),
    );
    // Emit current state after a microtask so the listener is set up
    Future.microtask(() {
      final order = _orders.where((o) => o.id == orderId).firstOrNull;
      _orderControllers[orderId]?.add(order);
    });
    return _orderControllers[orderId]!.stream;
  }

  @override
  Future<LaundryOrder?> getOrder(String id) async {
    return _orders.where((o) => o.id == id).firstOrNull;
  }

  @override
  Future<LaundryOrder> placeOrder(LaundryOrder order) async {
    _orders.insert(0, order);
    _emitAll();
    return order;
  }

  @override
  Future<LaundryOrder> updateStatus(
      String orderId, OrderStatus newStatus) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw Exception('Order not found');

    final order = _orders[idx];
    if (!BusinessRules.canTransition(order.status, newStatus)) {
      throw Exception(
        'Cannot move from ${order.status.label} to ${newStatus.label}',
      );
    }

    final updatedHistory =
        Map<OrderStatus, DateTime>.from(order.statusHistory);
    updatedHistory[newStatus] = DateTime.now();

    _orders[idx] = order.copyWith(
      status: newStatus,
      statusHistory: updatedHistory,
    );
    _emitAll();
    return _orders[idx];
  }

  @override
  Future<LaundryOrder> updateFinalQuantity(
      String orderId, double quantity) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw Exception('Order not found');

    _orders[idx] = _orders[idx].copyWith(
      finalQuantity: () => quantity,
    );
    _emitAll();
    return _orders[idx];
  }

  @override
  Future<LaundryOrder> markAsPaid(String orderId) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw Exception('Order not found');

    _orders[idx] = _orders[idx].copyWith(isPaid: true);
    _emitAll();
    return _orders[idx];
  }

  @override
  Future<String> nextOrderNumber() async {
    _orderCounter++;
    return 'WN-${_orderCounter.toString().padLeft(4, '0')}';
  }

  /// Gets current snapshot of all orders (not a stream).
  List<LaundryOrder> get currentOrders => List.unmodifiable(_orders);

  void dispose() {
    _allController.close();
    for (final c in _orderControllers.values) {
      c.close();
    }
  }
}
