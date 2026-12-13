import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/laundry_service.dart';
import 'services_repository.dart';

/// Cloud Firestore implementation of [ServicesRepository] with offline persistence.
class FirebaseServicesRepository implements ServicesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<LaundryService>> watchServices() {
    return _firestore.collection('services').snapshots().map((snapshot) {
      return snapshot.docs.map(_mapDocToService).toList();
    });
  }

  @override
  Stream<List<LaundryService>> watchActiveServices() {
    return _firestore
        .collection('services')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map(_mapDocToService).toList();
    });
  }

  @override
  Future<LaundryService?> getService(String id) async {
    final doc = await _firestore.collection('services').doc(id).get();
    if (!doc.exists) return null;
    return _mapDocToService(doc);
  }

  @override
  Future<void> addService(LaundryService service) async {
    await _firestore
        .collection('services')
        .doc(service.id)
        .set(_mapServiceToMap(service));
  }

  @override
  Future<void> updateService(LaundryService service) async {
    await _firestore
        .collection('services')
        .doc(service.id)
        .update(_mapServiceToMap(service));
  }

  @override
  Future<void> archiveService(String id) async {
    await _firestore.collection('services').doc(id).update({'isActive': false});
  }

  @override
  Future<double> getDeliveryFee() async {
    final doc =
        await _firestore.collection('settings').doc('deliveryFee').get();
    if (!doc.exists) return 30.0;
    return (doc.data()?['fee'] as num?)?.toDouble() ?? 30.0;
  }

  @override
  Future<void> updateDeliveryFee(double fee) async {
    await _firestore
        .collection('settings')
        .doc('deliveryFee')
        .set({'fee': fee});
  }

  LaundryService _mapDocToService(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final consumablesRaw = data['consumables'] as List<dynamic>? ?? [];
    final consumables = consumablesRaw.map((c) {
      final map = c as Map<String, dynamic>;
      return ServiceConsumable(
        itemId: map['itemId'] as String? ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
        basis: ConsumableBasis.fromString(map['basis'] as String?),
      );
    }).where((c) => c.itemId.isNotEmpty).toList();

    return LaundryService(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      rate: (data['rate'] as num?)?.toDouble() ?? 0.0,
      unit: data['unit'] == 'piece' ? ServiceUnit.piece : ServiceUnit.kg,
      iconKey: data['iconKey'] ?? 'local_laundry_service',
      isActive: data['isActive'] ?? true,
      consumables: consumables,
    );
  }

  Map<String, dynamic> _mapServiceToMap(LaundryService service) {
    return {
      'name': service.name,
      'description': service.description,
      'rate': service.rate,
      'unit': service.unit == ServiceUnit.piece ? 'piece' : 'kg',
      'iconKey': service.iconKey,
      'isActive': service.isActive,
      'consumables': service.consumables
          .map((c) => {
                'itemId': c.itemId,
                'quantity': c.quantity,
                'basis': c.basis.name,
              })
          .toList(),
    };
  }
}
