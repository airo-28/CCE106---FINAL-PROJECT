import 'dart:async';
import '../models/app_user.dart';
import '../repositories/customers_repository.dart';
import 'mock_auth_repository.dart';
import 'mock_orders_repository.dart';

/// In-memory mock implementation of [CustomersRepository].
/// Reads from the shared auth repository's user store.
class MockCustomersRepository implements CustomersRepository {
  final MockAuthRepository _authRepo;
  final MockOrdersRepository _ordersRepo;

  MockCustomersRepository(this._authRepo, this._ordersRepo);

  @override
  Stream<List<AppUser>> watchCustomers() async* {
    List<AppUser> currentCustomers() => _authRepo.allUsers.values
        .where((u) => u.role == UserRole.customer)
        .toList();

    yield currentCustomers();
    yield* Stream.periodic(
      const Duration(seconds: 1),
      (_) => currentCustomers(),
    );
  }

  @override
  Future<AppUser?> getCustomer(String id) async {
    return _authRepo.allUsers[id];
  }

  @override
  Future<int> getOrderCount(String customerId) async {
    return _ordersRepo.currentOrders
        .where((o) => o.customerId == customerId)
        .length;
  }
}
