import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../services/business_rules.dart';
import 'orders_repository.dart';

/// Cloud Firestore implementation of [OrdersRepository] with offline persistence.
class FirebaseOrdersRepository implements OrdersRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<LaundryOrder>> watchAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToOrder).toList());
  }

  @override
  Stream<List<LaundryOrder>> watchCustomerOrders(String customerId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToOrder).toList());
  }

  @override
  Stream<LaundryOrder?> watchOrder(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) => doc.exists ? _mapDocToOrder(doc) : null);
  }

  @override
  Future<LaundryOrder?> getOrder(String id) async {
    final doc = await _firestore.collection('orders').doc(id).get();
    if (!doc.exists) return null;
    return _mapDocToOrder(doc);
  }

  @override
  Future<LaundryOrder> placeOrder(LaundryOrder order) async {
    await _firestore
        .collection('orders')
        .doc(order.id)
        .set(_mapOrderToMap(order));
    return order;
  }

  @override
  Future<LaundryOrder> updateStatus(
      String orderId, OrderStatus newStatus) async {
    final docRef = _firestore.collection('orders').doc(orderId);
    final snap = await docRef.get();
    if (!snap.exists) throw Exception('Order not found');

    final order = _mapDocToOrder(snap);
    if (!BusinessRules.canTransition(order.status, newStatus)) {
      throw Exception(
        'Cannot move from ${order.status.label} to ${newStatus.label}',
      );
    }

    final updatedHistory =
        Map<OrderStatus, DateTime>.from(order.statusHistory);
    final now = DateTime.now();
    updatedHistory[newStatus] = now;

    await docRef.update({
      'status': newStatus.name,
      'statusHistory.${newStatus.name}': Timestamp.fromDate(now),
    });

    return order.copyWith(
      status: newStatus,
      statusHistory: updatedHistory,
    );
  }

  @override
  Future<LaundryOrder> updateFinalQuantity(
      String orderId, double quantity) async {
    final docRef = _firestore.collection('orders').doc(orderId);
    await docRef.update({'finalQuantity': quantity});
    final updatedDoc = await docRef.get();
    return _mapDocToOrder(updatedDoc);
  }

  @override
  Future<LaundryOrder> markAsPaid(String orderId) async {
    final docRef = _firestore.collection('orders').doc(orderId);
    await docRef.update({'isPaid': true});
    final updatedDoc = await docRef.get();
    return _mapDocToOrder(updatedDoc);
  }

  @override
  Future<String> nextOrderNumber() async {
    final counterRef = _firestore.collection('settings').doc('orderCounter');
    final nextVal = await _firestore.runTransaction<int>((tx) async {
      final snap = await tx.get(counterRef);
      final current = (snap.data()?['lastNumber'] as num?)?.toInt() ?? 0;
      final next = current + 1;
      tx.set(counterRef, {'lastNumber': next});
      return next;
    });
    return 'WN-${nextVal.toString().padLeft(4, '0')}';
  }

  LaundryOrder _mapDocToOrder(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final historyMapRaw = data['statusHistory'] as Map<String, dynamic>? ?? {};
    final history = <OrderStatus, DateTime>{};

    for (final status in OrderStatus.values) {
      if (historyMapRaw.containsKey(status.name)) {
        final val = historyMapRaw[status.name];
        if (val is Timestamp) {
          history[status] = val.toDate();
        }
      }
    }

    Address? address;
    if (data['address'] != null) {
      final a = data['address'] as Map<String, dynamic>;
      address = Address(
        id: a['id'] ?? '',
        province: a['province'] ?? '',
        municipality: a['municipality'] ?? '',
        barangay: a['barangay'] ?? '',
        street: a['street'] ?? '',
        landmark: a['landmark'] ?? '',
      );
    }

    return LaundryOrder(
      id: doc.id,
      orderNo: data['orderNo'] ?? '',
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      customerMobile: data['customerMobile'] ?? '',
      serviceId: data['serviceId'] as String?,
      serviceName: data['serviceName'] ?? '',
      serviceRate: (data['serviceRate'] as num?)?.toDouble() ?? 0.0,
      serviceUnit: data['serviceUnit'] ?? 'kg',
      estimatedQuantity: (data['estimatedQuantity'] as num?)?.toDouble() ?? 1.0,
      finalQuantity: (data['finalQuantity'] as num?)?.toDouble(),
      specialInstructions: data['specialInstructions'] ?? '',
      pickupMethod: data['pickupMethod'] == 'dropOffAtShop'
          ? PickupMethod.dropOffAtShop
          : PickupMethod.homePickup,
      returnMethod: data['returnMethod'] == 'shopPickup'
          ? ReturnMethod.shopPickup
          : ReturnMethod.delivery,
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      address: address,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: data['paymentMethod'] == 'cash'
          ? PaymentMethod.cash
          : PaymentMethod.gcash,
      isPaid: data['isPaid'] ?? false,
      status: OrderStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => OrderStatus.orderPlaced,
      ),
      statusHistory: history,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isWalkIn: data['isWalkIn'] ?? false,
      inventoryDeducted: data['inventoryDeducted'] ?? false,
    );
  }

  Map<String, dynamic> _mapOrderToMap(LaundryOrder order) {
    return {
      'orderNo': order.orderNo,
      'customerId': order.customerId,
      'customerName': order.customerName,
      'customerMobile': order.customerMobile,
      'serviceId': order.serviceId,
      'serviceName': order.serviceName,
      'serviceRate': order.serviceRate,
      'serviceUnit': order.serviceUnit,
      'estimatedQuantity': order.estimatedQuantity,
      'finalQuantity': order.finalQuantity,
      'specialInstructions': order.specialInstructions,
      'pickupMethod': order.pickupMethod.name,
      'returnMethod': order.returnMethod.name,
      'scheduledAt': Timestamp.fromDate(order.scheduledAt),
      'address': order.address != null
          ? {
              'id': order.address!.id,
              'province': order.address!.province,
              'municipality': order.address!.municipality,
              'barangay': order.address!.barangay,
              'street': order.address!.street,
              'landmark': order.address!.landmark,
            }
          : null,
      'deliveryFee': order.deliveryFee,
      'paymentMethod': order.paymentMethod.name,
      'isPaid': order.isPaid,
      'status': order.status.name,
      'statusHistory': {
        for (final entry in order.statusHistory.entries)
          entry.key.name: Timestamp.fromDate(entry.value),
      },
      'createdAt': Timestamp.fromDate(order.createdAt),
      'isWalkIn': order.isWalkIn,
      'inventoryDeducted': order.inventoryDeducted,
    };
  }
}
