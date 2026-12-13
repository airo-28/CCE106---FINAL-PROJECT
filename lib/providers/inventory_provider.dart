// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/models/inventory_item.dart';
import '../data/models/stock_movement.dart';
import '../data/repositories/inventory_repository.dart';
import '../data/services/inventory_rules.dart';

/// Manages shop supply inventory and stock movement streams.
class InventoryProvider extends ChangeNotifier {
  final InventoryRepository _inventoryRepository;

  List<InventoryItem> _items = [];
  List<StockMovement> _movements = [];
  bool _isLoading = true;
  StreamSubscription<List<InventoryItem>>? _itemsSub;
  StreamSubscription<List<StockMovement>>? _movementsSub;

  InventoryProvider({required InventoryRepository inventoryRepository})
      : _inventoryRepository = inventoryRepository {
    _itemsSub = _inventoryRepository.watchItems().listen((list) {
      _items = list;
      _isLoading = false;
      notifyListeners();
    });
    _movementsSub = _inventoryRepository.watchAllMovements().listen((list) {
      _movements = list;
      notifyListeners();
    });
  }

  List<InventoryItem> get items => _items;
  List<InventoryItem> get activeItems =>
      _items.where((i) => i.isActive).toList();
  List<StockMovement> get movements => _movements;
  bool get isLoading => _isLoading;

  Map<String, InventoryItem> get itemsById => {
        for (final item in _items) item.id: item,
      };

  List<InventoryItem> get lowOrOutItems => _items
      .where((i) =>
          i.isActive && InventoryRules.stockStatus(i) != StockStatus.ok)
      .toList();

  Stream<InventoryItem?> watchItem(String itemId) =>
      _inventoryRepository.watchItem(itemId);

  Stream<List<StockMovement>> watchMovements(String itemId) =>
      _inventoryRepository.watchMovements(itemId);

  Future<void> addItem(InventoryItem item) =>
      _inventoryRepository.addItem(item);

  Future<void> updateItem(InventoryItem item) =>
      _inventoryRepository.updateItem(item);

  Future<void> restockItem({
    required String itemId,
    required double quantity,
    required String createdBy,
    String note = '',
  }) =>
      _inventoryRepository.restockItem(
        itemId: itemId,
        quantity: quantity,
        createdBy: createdBy,
        note: note,
      );

  Future<void> adjustItem({
    required String itemId,
    required double quantityChange,
    required StockMovementType type,
    required String createdBy,
    required String note,
  }) =>
      _inventoryRepository.adjustItem(
        itemId: itemId,
        quantityChange: quantityChange,
        type: type,
        createdBy: createdBy,
        note: note,
      );

  @override
  void dispose() {
    _itemsSub?.cancel();
    _movementsSub?.cancel();
    super.dispose();
  }
}
