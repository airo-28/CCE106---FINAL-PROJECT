import '../models/laundry_service.dart';

/// Abstract interface for managing laundry services.
abstract class ServicesRepository {
  /// Stream of all services (for live updates).
  Stream<List<LaundryService>> watchServices();

  /// Stream of active-only services (for customer view).
  Stream<List<LaundryService>> watchActiveServices();

  /// Gets a service by ID.
  Future<LaundryService?> getService(String id);

  /// Adds a new service.
  Future<void> addService(LaundryService service);

  /// Updates an existing service.
  Future<void> updateService(LaundryService service);

  /// Archives (deactivates) a service.
  Future<void> archiveService(String id);

  /// Gets the current delivery fee.
  Future<double> getDeliveryFee();

  /// Updates the delivery fee.
  Future<void> updateDeliveryFee(double fee);
}
