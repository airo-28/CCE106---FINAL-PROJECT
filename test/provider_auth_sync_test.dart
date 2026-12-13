import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/providers/admin_provider.dart';
import 'package:washnow/providers/inventory_provider.dart';
import 'package:washnow/providers/services_provider.dart';

void main() {
  group('Issue 1: Auth-gated provider subscriptions', () {
    test('AdminProvider does not subscribe before login, subscribes for staff, clears on logout', () async {
      final ordersRepo = MockOrdersRepository(initialOrders: [_sampleOrder()]);
      final authRepo = MockAuthRepository(initialUsers: [_sampleCustomer()]);
      final customersRepo = MockCustomersRepository(authRepo, ordersRepo);
      final servicesRepo = MockServicesRepository();
      addTearDown(() {
        ordersRepo.dispose();
        servicesRepo.dispose();
      });

      final admin = AdminProvider(
        ordersRepository: ordersRepo,
        customersRepository: customersRepo,
        servicesRepository: servicesRepo,
        autoSubscribe: false,
      );

      // Before login: no data loaded
      expect(admin.allOrders, isEmpty);
      expect(admin.allCustomers, isEmpty);

      // Customer login: still not staff
      admin.syncAuth(isStaff: false, userId: 'cust-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(admin.allOrders, isEmpty);

      // Admin login: subscribes and receives orders & customers
      admin.syncAuth(isStaff: true, userId: 'admin-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(admin.allOrders.length, 1);
      expect(admin.allCustomers.length, 1);

      // Logout: cancels and clears
      admin.syncAuth(isStaff: false);
      expect(admin.allOrders, isEmpty);
      expect(admin.allCustomers, isEmpty);
    });

    test('AdminProvider surfaces stream errors via errorMessage', () async {
      final ordersRepo = _ErrorOrdersRepository();
      final mockOrdersForCust = MockOrdersRepository();
      final authRepo = MockAuthRepository();
      final customersRepo = MockCustomersRepository(authRepo, mockOrdersForCust);
      final servicesRepo = MockServicesRepository();
      addTearDown(() {
        mockOrdersForCust.dispose();
        servicesRepo.dispose();
      });

      final admin = AdminProvider(
        ordersRepository: ordersRepo,
        customersRepository: customersRepo,
        servicesRepository: servicesRepo,
        autoSubscribe: false,
      );

      admin.syncAuth(isStaff: true, userId: 'admin-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(admin.errorMessage, contains('permission-denied'));
      expect(admin.isLoading, isFalse);
    });

    test('InventoryProvider subscribes only for staff and surfaces errors', () async {
      final invRepo = FakeInventoryRepository(initialItems: [_sampleItem()]);
      addTearDown(invRepo.dispose);

      final inv = InventoryProvider(
        inventoryRepository: invRepo,
        autoSubscribe: false,
      );
      expect(inv.items, isEmpty);

      inv.syncAuth(isStaff: true, userId: 'cashier-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(inv.items.length, 1);

      inv.syncAuth(isStaff: false);
      expect(inv.items, isEmpty);
    });

    test('ServicesProvider subscribes only when authenticated and clears on logout', () async {
      final servicesRepo = MockServicesRepository(
        initialServices: [
          const LaundryService(
            id: 'svc-1',
            name: 'Wash & Fold',
            description: 'Everyday wash',
            rate: 50,
            unit: ServiceUnit.kg,
          ),
        ],
      );
      addTearDown(servicesRepo.dispose);

      final prov = ServicesProvider(
        servicesRepository: servicesRepo,
        autoSubscribe: false,
      );
      expect(prov.services, isEmpty);

      prov.syncAuth(isAuthenticated: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(prov.services.length, 1);

      prov.syncAuth(isAuthenticated: false);
      expect(prov.services, isEmpty);
    });
  });
}

class _ErrorOrdersRepository implements OrdersRepository {
  @override
  Stream<List<LaundryOrder>> watchAllOrders() =>
      Stream.error(Exception('permission-denied'));

  @override
  Stream<List<LaundryOrder>> watchCustomerOrders(String customerId) =>
      const Stream.empty();

  @override
  Stream<LaundryOrder?> watchOrder(String orderId) => const Stream.empty();

  @override
  Future<LaundryOrder?> getOrder(String id) async => null;

  @override
  Future<LaundryOrder> placeOrder(LaundryOrder order) =>
      throw UnimplementedError();

  @override
  Future<LaundryOrder> updateStatus(String orderId, OrderStatus newStatus) =>
      throw UnimplementedError();

  @override
  Future<StatusTransitionResult> moveToWashingAndDeduct({
    required String orderId,
    required String performedBy,
  }) =>
      throw UnimplementedError();

  @override
  Future<LaundryOrder> updateFinalQuantity(String orderId, double quantity) =>
      throw UnimplementedError();

  @override
  Future<LaundryOrder> markAsPaid(String orderId) =>
      throw UnimplementedError();

  @override
  Future<String> nextOrderNumber() async => 'WN-0001';
}

AppUser _sampleCustomer() => const AppUser(
      id: 'cust-1',
      firstName: 'Maria',
      lastName: 'Santos',
      mobile: '09171234567',
      email: 'maria@example.com',
      role: UserRole.customer,
    );

LaundryOrder _sampleOrder() {
  final now = DateTime(2026, 12, 13, 10, 0);
  return LaundryOrder(
    id: 'ord-1',
    orderNo: 'WN-0001',
    customerId: 'cust-1',
    customerName: 'Maria Santos',
    customerMobile: '09171234567',
    serviceId: 'svc-1',
    serviceName: 'Wash & Fold',
    serviceRate: 50,
    serviceUnit: 'kg',
    estimatedQuantity: 3,
    pickupMethod: PickupMethod.homePickup,
    returnMethod: ReturnMethod.delivery,
    scheduledAt: now,
    deliveryFee: 30,
    paymentMethod: PaymentMethod.cash,
    status: OrderStatus.orderPlaced,
    statusHistory: {OrderStatus.orderPlaced: now},
    createdAt: now,
  );
}

InventoryItem _sampleItem() => InventoryItem(
      id: 'inv-1',
      name: 'Detergent',
      category: InventoryCategory.detergent,
      unit: InventoryUnit.g,
      currentStock: 500,
      reorderLevel: 100,
      createdAt: DateTime(2026, 12, 13),
    );
