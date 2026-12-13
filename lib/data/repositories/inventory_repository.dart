import '../models/inventory_item.dart';
import '../models/stock_movement.dart';

/// Contract for managing shop supply inventory and stock movements.
abstract class InventoryRepository {
  Stream<List<InventoryItem>> watchItems();
  Stream<InventoryItem?> watchItem(String itemId);
  Stream<List<StockMovement>> watchMovements(String itemId);
  Stream<List<StockMovement>> watchAllMovements();

  Future<void> addItem(InventoryItem item);
  Future<void> updateItem(InventoryItem item);

  /// Adds [quantity] to [itemId] and records a `restock` movement atomically.
  Future<void> restockItem({
    required String itemId,
    required double quantity,
    required String createdBy,
    String note = '',
  });

  /// Applies a signed [quantityChange] (`adjustment` or `waste`) and records
  /// the movement atomically.
  Future<void> adjustItem({
    required String itemId,
    required double quantityChange,
    required StockMovementType type,
    required String createdBy,
    required String note,
  });
}
