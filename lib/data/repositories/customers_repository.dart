import '../models/app_user.dart';

/// Abstract interface for managing customer records (admin view).
abstract class CustomersRepository {
  /// Stream of all customers.
  Stream<List<AppUser>> watchCustomers();

  /// Gets a customer by ID.
  Future<AppUser?> getCustomer(String id);

  /// Gets the order count for a customer.
  Future<int> getOrderCount(String customerId);
}
