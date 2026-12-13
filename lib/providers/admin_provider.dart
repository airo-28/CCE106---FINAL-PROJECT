// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/config.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

enum AdminDateRange { today, sevenDays, thirtyDays }

class AdminProvider extends ChangeNotifier {
  final OrdersRepository _ordersRepository;
  final CustomersRepository _customersRepository;
  final ServicesRepository _servicesRepository;

  AdminDateRange _selectedRange = AdminDateRange.today;
  String _ordersSearchQuery = '';
  OrderStatus? _statusFilter;
  String _customerSearchQuery = '';

  List<LaundryOrder> _allOrders = [];
  List<AppUser> _allCustomers = [];
  StreamSubscription? _ordersSub;
  StreamSubscription? _customersSub;
  bool _isLoading = true;
  String? _errorMessage;
  String? _subscribedUserId;
  bool _subscribedIsStaff = false;

  AdminProvider({
    required OrdersRepository ordersRepository,
    required CustomersRepository customersRepository,
    required ServicesRepository servicesRepository,
    bool autoSubscribe = true,
  })  : _ordersRepository = ordersRepository,
        _customersRepository = customersRepository,
        _servicesRepository = servicesRepository {
    if (autoSubscribe) {
      _startSubscriptions();
    } else {
      _isLoading = false;
    }
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AdminDateRange get selectedRange => _selectedRange;
  String get ordersSearchQuery => _ordersSearchQuery;
  OrderStatus? get statusFilter => _statusFilter;
  String get customerSearchQuery => _customerSearchQuery;

  List<LaundryOrder> get allOrders => _allOrders;
  List<AppUser> get allCustomers => _allCustomers;

  Stream<List<LaundryOrder>> watchAllOrders() => _ordersRepository.watchAllOrders();
  Stream<List<AppUser>> watchCustomers() => _customersRepository.watchCustomers();
  Stream<List<LaundryService>> watchServices() => _servicesRepository.watchServices();

  /// Subscribes only when a staff user (admin/cashier) is signed in, and
  /// re-subscribes on user or role change.
  void syncAuth({required bool isStaff, String? userId}) {
    if (!isStaff || userId == null) {
      if (_subscribedIsStaff || _ordersSub != null || _customersSub != null) {
        _stopSubscriptions();
      }
      return;
    }
    if (_subscribedIsStaff && _subscribedUserId == userId) return;
    _subscribedUserId = userId;
    _subscribedIsStaff = true;
    _startSubscriptions();
  }

  void _startSubscriptions() {
    _ordersSub?.cancel();
    _customersSub?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _ordersSub = _ordersRepository.watchAllOrders().listen(
      (orders) {
        _allOrders = orders;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object e) {
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );

    _customersSub = _customersRepository.watchCustomers().listen(
      (customers) {
        _allCustomers = customers;
        notifyListeners();
      },
      onError: (Object e) {
        _errorMessage ??= e.toString();
        notifyListeners();
      },
    );
  }

  void _stopSubscriptions() {
    _subscribedUserId = null;
    _subscribedIsStaff = false;
    _ordersSub?.cancel();
    _ordersSub = null;
    _customersSub?.cancel();
    _customersSub = null;
    _allOrders = [];
    _allCustomers = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void setDateRange(AdminDateRange range) {
    _selectedRange = range;
    notifyListeners();
  }

  void setOrdersSearchQuery(String q) {
    _ordersSearchQuery = q;
    notifyListeners();
  }

  void setStatusFilter(OrderStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCustomerSearchQuery(String q) {
    _customerSearchQuery = q;
    notifyListeners();
  }

  DateTime get rangeStartDate {
    final now = DateTime.now();
    switch (_selectedRange) {
      case AdminDateRange.today:
        return DateTime(now.year, now.month, now.day);
      case AdminDateRange.sevenDays:
        return DateTime(now.year, now.month, now.day - 7);
      case AdminDateRange.thirtyDays:
        return DateTime(now.year, now.month, now.day - 30);
    }
  }

  List<LaundryOrder> get filteredOrdersByRange {
    final start = rangeStartDate;
    return _allOrders.where((o) => o.createdAt.isAfter(start)).toList();
  }

  // Dashboard Stats
  int get newOrdersCount =>
      _allOrders.where((o) => o.status == OrderStatus.orderPlaced).length;

  int get pickupsTodayCount {
    final today = DateTime.now();
    return _allOrders.where((o) {
      final isSameDay = o.scheduledAt.year == today.year &&
          o.scheduledAt.month == today.month &&
          o.scheduledAt.day == today.day;
      return isSameDay &&
          o.pickupMethod == PickupMethod.homePickup &&
          (o.status == OrderStatus.orderPlaced || o.status == OrderStatus.pickedUp);
    }).length;
  }

  int get inProgressCount => _allOrders.where((o) =>
      o.status == OrderStatus.pickedUp || o.status == OrderStatus.washing).length;

  int get readyForDeliveryCount =>
      _allOrders.where((o) => o.status == OrderStatus.readyForDelivery).length;

  double get salesInSelectedRange {
    return filteredOrdersByRange
        .where((o) => o.isPaid)
        .fold(0.0, (sum, o) => sum + o.total);
  }

  /// Daily paid sales totals for the last 7 days (oldest to today).
  List<double> get last7DaysSales {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return _allOrders
          .where(
            (o) =>
                o.isPaid &&
                o.createdAt.year == day.year &&
                o.createdAt.month == day.month &&
                o.createdAt.day == day.day,
          )
          .fold(0.0, (sum, o) => sum + o.total);
    });
  }

  // Filtered orders for Admin Orders Page
  List<LaundryOrder> get ordersListFiltered {
    return _allOrders.where((order) {
      final matchesSearch = _ordersSearchQuery.isEmpty ||
          order.orderNo.toLowerCase().contains(_ordersSearchQuery.toLowerCase()) ||
          order.customerName.toLowerCase().contains(_ordersSearchQuery.toLowerCase()) ||
          order.customerMobile.contains(_ordersSearchQuery);
      final matchesStatus =
          _statusFilter == null || order.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  // Filtered customers for Admin Customers Page
  List<AppUser> get customersListFiltered {
    return _allCustomers.where((c) {
      final query = _customerSearchQuery.toLowerCase();
      return _customerSearchQuery.isEmpty ||
          c.fullName.toLowerCase().contains(query) ||
          c.mobile.contains(query) ||
          c.savedAddresses.any((a) => a.barangay.toLowerCase().contains(query));
    }).toList();
  }

  Future<int> getCustomerOrderCount(String customerId) =>
      _customersRepository.getOrderCount(customerId);

  // Actions
  Future<LaundryOrder> createWalkInOrder({
    required String customerName,
    required String mobile,
    required LaundryService service,
    required double weight,
  }) async {
    final orderNo = await _ordersRepository.nextOrderNumber();
    final now = DateTime.now();
    final order = LaundryOrder(
      id: const Uuid().v4(),
      orderNo: orderNo,
      customerId: 'walkin-${const Uuid().v4().substring(0, 8)}',
      customerName: customerName.trim(),
      customerMobile: mobile.trim(),
      serviceId: service.id,
      serviceName: service.name,
      serviceRate: service.rate,
      serviceUnit: service.unitLabel,
      estimatedQuantity: weight,
      finalQuantity: weight,
      pickupMethod: PickupMethod.dropOffAtShop,
      returnMethod: ReturnMethod.shopPickup,
      scheduledAt: now,
      deliveryFee: 0.0,
      paymentMethod: PaymentMethod.cash,
      isPaid: false,
      status: OrderStatus.pickedUp,
      statusHistory: {
        OrderStatus.orderPlaced: now,
        OrderStatus.pickedUp: now,
      },
      createdAt: now,
      isWalkIn: true,
    );

    return await _ordersRepository.placeOrder(order);
  }

  Future<LaundryOrder> updateOrderStatus(String orderId, OrderStatus nextStatus) async {
    return await _ordersRepository.updateStatus(orderId, nextStatus);
  }

  /// Advances status by 1 step, deducting inventory atomically when moving to Washing.
  Future<List<String>> advanceOrderStatus(
    LaundryOrder order, {
    required String performedBy,
  }) async {
    final next = order.status.next;
    if (next == null) return const [];
    if (next == OrderStatus.washing) {
      final result = await _ordersRepository.moveToWashingAndDeduct(
        orderId: order.id,
        performedBy: performedBy,
      );
      return result.lowStockWarnings;
    }
    await _ordersRepository.updateStatus(order.id, next);
    return const [];
  }

  Future<LaundryOrder> updateOrderWeight(String orderId, double weight) async {
    return await _ordersRepository.updateFinalQuantity(orderId, weight);
  }

  Future<LaundryOrder> markOrderPaid(String orderId) async {
    return await _ordersRepository.markAsPaid(orderId);
  }

  Future<void> addService(LaundryService service) =>
      _servicesRepository.addService(service);

  Future<void> updateService(LaundryService service) =>
      _servicesRepository.updateService(service);

  Future<void> archiveService(String id) =>
      _servicesRepository.archiveService(id);

  Future<double> getDeliveryFee() =>
      _servicesRepository.getDeliveryFee();

  Future<void> updateDeliveryFee(double fee) {
    AppConfig.defaultDeliveryFee = fee;
    return _servicesRepository.updateDeliveryFee(fee);
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    _customersSub?.cancel();
    super.dispose();
  }
}
