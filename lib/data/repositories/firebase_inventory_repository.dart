import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/inventory_item.dart';
import '../models/stock_movement.dart';
import 'inventory_repository.dart';

/// Cloud Firestore implementation of [InventoryRepository].
class FirebaseInventoryRepository implements InventoryRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<InventoryItem>> watchItems() {
    return _firestore
        .collection('inventoryItems')
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToItem).toList());
  }

  @override
  Stream<InventoryItem?> watchItem(String itemId) {
    return _firestore
        .collection('inventoryItems')
        .doc(itemId)
        .snapshots()
        .map((doc) => doc.exists ? _mapDocToItem(doc) : null);
  }

  @override
  Stream<List<StockMovement>> watchMovements(String itemId) {
    return _firestore
        .collection('stockMovements')
        .where('itemId', isEqualTo: itemId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToMovement).toList());
  }

  @override
  Stream<List<StockMovement>> watchAllMovements() {
    return _firestore
        .collection('stockMovements')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_mapDocToMovement).toList());
  }

  @override
  Future<void> addItem(InventoryItem item) async {
    await _firestore
        .collection('inventoryItems')
        .doc(item.id)
        .set(_mapItemToMap(item));
  }

  @override
  Future<void> updateItem(InventoryItem item) async {
    await _firestore
        .collection('inventoryItems')
        .doc(item.id)
        .update(_mapItemToMap(item));
  }

  @override
  Future<void> restockItem({
    required String itemId,
    required double quantity,
    required String createdBy,
    String note = '',
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Restock quantity must be positive');
    }
    await _applyStockTransaction(
      itemId: itemId,
      quantityChange: quantity,
      type: StockMovementType.restock,
      createdBy: createdBy,
      note: note,
    );
  }

  @override
  Future<void> adjustItem({
    required String itemId,
    required double quantityChange,
    required StockMovementType type,
    required String createdBy,
    required String note,
  }) async {
    if (quantityChange == 0) {
      throw ArgumentError('Adjustment quantity cannot be zero');
    }
    if (note.trim().isEmpty) {
      throw ArgumentError('A reason is required for stock adjustments');
    }
    await _applyStockTransaction(
      itemId: itemId,
      quantityChange: quantityChange,
      type: type,
      createdBy: createdBy,
      note: note.trim(),
    );
  }

  Future<void> _applyStockTransaction({
    required String itemId,
    required double quantityChange,
    required StockMovementType type,
    required String createdBy,
    required String note,
  }) async {
    final itemRef = _firestore.collection('inventoryItems').doc(itemId);
    final movementId = const Uuid().v4();
    final movementRef =
        _firestore.collection('stockMovements').doc(movementId);
    final now = DateTime.now();

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(itemRef);
      if (!snap.exists) throw Exception('Inventory item not found');

      final current =
          (snap.data()?['currentStock'] as num?)?.toDouble() ?? 0.0;
      tx.update(itemRef, {'currentStock': current + quantityChange});
      tx.set(movementRef, {
        'itemId': itemId,
        'type': type.name,
        'quantityChange': quantityChange,
        'note': note,
        'orderId': null,
        'orderNo': null,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(now),
      });
    });
  }

  InventoryItem _mapDocToItem(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return InventoryItem(
      id: doc.id,
      name: data['name'] ?? '',
      category: InventoryCategory.fromString(data['category'] as String?),
      unit: InventoryUnit.fromString(data['unit'] as String?),
      currentStock: (data['currentStock'] as num?)?.toDouble() ?? 0.0,
      reorderLevel: (data['reorderLevel'] as num?)?.toDouble() ?? 0.0,
      unitCost: (data['unitCost'] as num?)?.toDouble(),
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> _mapItemToMap(InventoryItem item) {
    return {
      'name': item.name,
      'category': item.category.name,
      'unit': item.unit.label,
      'currentStock': item.currentStock,
      'reorderLevel': item.reorderLevel,
      'unitCost': item.unitCost,
      'isActive': item.isActive,
      'createdAt': Timestamp.fromDate(item.createdAt),
    };
  }

  StockMovement _mapDocToMovement(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return StockMovement(
      id: doc.id,
      itemId: data['itemId'] ?? '',
      type: StockMovementType.fromString(data['type'] as String?),
      quantityChange: (data['quantityChange'] as num?)?.toDouble() ?? 0.0,
      note: data['note'] ?? '',
      orderId: data['orderId'] as String?,
      orderNo: data['orderNo'] as String?,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
