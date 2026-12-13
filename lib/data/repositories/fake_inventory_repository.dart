import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/inventory_item.dart';
import '../models/stock_movement.dart';
import 'inventory_repository.dart';

/// In-memory fake implementation of [InventoryRepository] for unit/widget tests.
class FakeInventoryRepository implements InventoryRepository {
  final List<InventoryItem> _items = [];
  final List<StockMovement> _movements = [];
  final _itemsController = StreamController<List<InventoryItem>>.broadcast();
  final _movementsController =
      StreamController<List<StockMovement>>.broadcast();

  FakeInventoryRepository({
    List<InventoryItem> initialItems = const [],
    List<StockMovement> initialMovements = const [],
  }) {
    _items.addAll(initialItems);
    _movements.addAll(initialMovements);
  }

  void _emitItems() => _itemsController.add(List.unmodifiable(_items));
  void _emitMovements() =>
      _movementsController.add(List.unmodifiable(_movements));

  @override
  Stream<List<InventoryItem>> watchItems() async* {
    yield List.unmodifiable(_items);
    yield* _itemsController.stream;
  }

  @override
  Stream<InventoryItem?> watchItem(String itemId) async* {
    yield _items.where((i) => i.id == itemId).firstOrNull;
    yield* _itemsController.stream
        .map((list) => list.where((i) => i.id == itemId).firstOrNull);
  }

  @override
  Stream<List<StockMovement>> watchMovements(String itemId) async* {
    yield _sortedForItem(itemId);
    yield* _movementsController.stream.map((_) => _sortedForItem(itemId));
  }

  @override
  Stream<List<StockMovement>> watchAllMovements() async* {
    yield _sortedAll();
    yield* _movementsController.stream.map((_) => _sortedAll());
  }

  List<StockMovement> _sortedForItem(String itemId) {
    return _movements.where((m) => m.itemId == itemId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<StockMovement> _sortedAll() {
    return List<StockMovement>.from(_movements)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> addItem(InventoryItem item) async {
    _items.add(item);
    _emitItems();
  }

  @override
  Future<void> updateItem(InventoryItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx >= 0) {
      _items[idx] = item;
      _emitItems();
    }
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
    _applyMovement(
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
    _applyMovement(
      itemId: itemId,
      quantityChange: quantityChange,
      type: type,
      createdBy: createdBy,
      note: note.trim(),
    );
  }

  void _applyMovement({
    required String itemId,
    required double quantityChange,
    required StockMovementType type,
    required String createdBy,
    required String note,
    String? orderId,
    String? orderNo,
  }) {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx < 0) throw Exception('Inventory item not found');

    final item = _items[idx];
    _items[idx] = item.copyWith(
      currentStock: item.currentStock + quantityChange,
    );
    _movements.add(
      StockMovement(
        id: const Uuid().v4(),
        itemId: itemId,
        type: type,
        quantityChange: quantityChange,
        note: note,
        orderId: orderId,
        orderNo: orderNo,
        createdBy: createdBy,
        createdAt: DateTime.now(),
      ),
    );
    _emitItems();
    _emitMovements();
  }

  void dispose() {
    _itemsController.close();
    _movementsController.close();
  }
}
