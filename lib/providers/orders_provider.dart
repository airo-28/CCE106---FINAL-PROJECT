// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';
import '../data/models/laundry_order.dart';
import '../data/repositories/orders_repository.dart';

class OrdersProvider extends ChangeNotifier {
  final OrdersRepository _ordersRepository;

  OrdersProvider({required OrdersRepository ordersRepository})
      : _ordersRepository = ordersRepository;

  Stream<List<LaundryOrder>> watchCustomerOrders(String customerId) =>
      _ordersRepository.watchCustomerOrders(customerId);

  Stream<LaundryOrder?> watchOrder(String orderId) =>
      _ordersRepository.watchOrder(orderId);

  Future<LaundryOrder?> getOrder(String id) =>
      _ordersRepository.getOrder(id);

  Future<String> nextOrderNumber() =>
      _ordersRepository.nextOrderNumber();

  Future<LaundryOrder> placeOrder(LaundryOrder order) async {
    final created = await _ordersRepository.placeOrder(order);
    notifyListeners();
    return created;
  }

  Future<LaundryOrder> updateStatus(String orderId, OrderStatus newStatus) async {
    final updated = await _ordersRepository.updateStatus(orderId, newStatus);
    notifyListeners();
    return updated;
  }

  Future<LaundryOrder> updateFinalQuantity(String orderId, double quantity) async {
    final updated = await _ordersRepository.updateFinalQuantity(orderId, quantity);
    notifyListeners();
    return updated;
  }

  Future<LaundryOrder> markAsPaid(String orderId) async {
    final updated = await _ordersRepository.markAsPaid(orderId);
    notifyListeners();
    return updated;
  }
}
