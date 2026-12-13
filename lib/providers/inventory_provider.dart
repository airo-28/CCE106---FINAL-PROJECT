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
  String? _errorMessage;
  String? _subscribedUserId;
  bool _subscribedIsStaff = false;
  StreamSubscription<List<InventoryItem>>? _itemsSub;
  StreamSubscription<List<StockMovement>>? _movementsSub;

  InventoryProvider({
    required InventoryRepository inventoryRepository,
    bool autoSubscribe = true,
  }) : _inventoryRepository = inventoryRepository {
    if (autoSubscribe) {
      _startSubscriptions();
    } else {
      _isLoading = false;
    }
  }

  List<InventoryItem> get items => _items;
  List<InventoryItem> get activeItems =>
      _items.where((i) => i.isActive).toList();
  List<StockMovement> get movements => _movements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Subscribes only when a staff user (admin/cashier) is signed in, and
  /// re-subscribes on user or role change.
  void syncAuth({required bool isStaff, String? userId}) {
    if (!isStaff || userId == null) {
      if (_subscribedIsStaff || _itemsSub != null || _movementsSub != null) {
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
    _itemsSub?.cancel();
    _movementsSub?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _itemsSub = _inventoryRepository.watchItems().listen(
      (list) {
        _items = list;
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
    _movementsSub = _inventoryRepository.watchAllMovements().listen(
      (list) {
        _movements = list;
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
    _itemsSub?.cancel();
    _itemsSub = null;
    _movementsSub?.cancel();
    _movementsSub = null;
    _items = [];
    _movements = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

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
