import '../models/laundry_order.dart';

/// Result returned when advancing an order status, with optional stock warnings.
class StatusTransitionResult {
  final LaundryOrder order;
  final List<String> lowStockWarnings;

  const StatusTransitionResult(
    this.order, [
    this.lowStockWarnings = const [],
  ]);
}

/// Abstract interface for managing orders.
abstract class OrdersRepository {
  /// Stream of all orders (admin view).
  Stream<List<LaundryOrder>> watchAllOrders();

  /// Stream of orders for a specific customer.
  Stream<List<LaundryOrder>> watchCustomerOrders(String customerId);

  /// Stream of a single order (for tracking).
  Stream<LaundryOrder?> watchOrder(String orderId);

  /// Gets an order by ID.
  Future<LaundryOrder?> getOrder(String id);

  /// Places a new order and returns the created order.
  Future<LaundryOrder> placeOrder(LaundryOrder order);

  /// Updates the order status (must be one step forward).
  Future<LaundryOrder> updateStatus(String orderId, OrderStatus newStatus);

  /// Atomically moves an order to Washing and deducts linked service consumables.
  Future<StatusTransitionResult> moveToWashingAndDeduct({
    required String orderId,
    required String performedBy,
  });

  /// Updates the final quantity (weight) and recalculates total.
  Future<LaundryOrder> updateFinalQuantity(String orderId, double quantity);

  /// Marks an order as paid.
  Future<LaundryOrder> markAsPaid(String orderId);

  /// Generates the next order number.
  Future<String> nextOrderNumber();
}
