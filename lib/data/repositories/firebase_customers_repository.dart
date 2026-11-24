import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import 'customers_repository.dart';

/// Cloud Firestore implementation of [CustomersRepository].
class FirebaseCustomersRepository implements CustomersRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<AppUser>> watchCustomers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'customer')
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToUser).toList());
  }

  @override
  Future<AppUser?> getCustomer(String id) async {
    final doc = await _firestore.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return _mapDocToUser(doc);
  }

  @override
  Future<int> getOrderCount(String customerId) async {
    final snap = await _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .count()
        .get();
    return snap.count ?? 0;
  }

  AppUser _mapDocToUser(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final addrs = (data['savedAddresses'] as List<dynamic>?) ?? [];
    return AppUser(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      mobile: data['mobile'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] == 'admin' ? UserRole.admin : UserRole.customer,
      savedAddresses: addrs
          .map((a) => Address(
                id: a['id'] ?? '',
                province: a['province'] ?? '',
                municipality: a['municipality'] ?? '',
                barangay: a['barangay'] ?? '',
                street: a['street'] ?? '',
                landmark: a['landmark'] ?? '',
              ))
          .toList(),
    );
  }
}
