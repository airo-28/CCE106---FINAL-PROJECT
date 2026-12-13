import '../models/inventory_item.dart';
import '../models/laundry_service.dart';

/// Stock level classification for an [InventoryItem].
enum StockStatus {
  ok,
  low,
  out;

  String get label {
    switch (this) {
      case StockStatus.ok:
        return 'OK';
      case StockStatus.low:
        return 'Low';
      case StockStatus.out:
        return 'Out';
    }
  }
}

/// Pure Dart business rules for inventory consumption and stock thresholds.
class InventoryRules {
  InventoryRules._();

  /// Classifies current stock against [InventoryItem.reorderLevel].
  static StockStatus stockStatus(InventoryItem item) {
    if (item.currentStock <= 0) return StockStatus.out;
    if (item.currentStock <= item.reorderLevel) return StockStatus.low;
    return StockStatus.ok;
  }

  /// Calculates item quantities to deduct for an order.
  ///
  /// Returns a map of `itemId -> positive quantity` in each item's own unit.
  static Map<String, double> consumptionForOrder({
    required List<ServiceConsumable> consumables,
    required double effectiveQuantity,
  }) {
    final result = <String, double>{};
    if (effectiveQuantity <= 0) return result;

    for (final c in consumables) {
      if (c.itemId.isEmpty || c.quantity <= 0) continue;
      final amount = c.basis == ConsumableBasis.perServiceUnit
          ? c.quantity * effectiveQuantity
          : c.quantity;
      result[c.itemId] = (result[c.itemId] ?? 0.0) + amount;
    }
    return result;
  }

  /// Estimates total supply cost in pesos for consumables with a set `unitCost`.
  static double estimatedSupplyCost({
    required List<ServiceConsumable> consumables,
    required Map<String, InventoryItem> itemsById,
    double effectiveQuantity = 1.0,
  }) {
    final usage = consumptionForOrder(
      consumables: consumables,
      effectiveQuantity: effectiveQuantity,
    );
    var total = 0.0;
    for (final entry in usage.entries) {
      final cost = itemsById[entry.key]?.unitCost;
      if (cost != null && cost > 0) {
        total += cost * entry.value;
      }
    }
    return total;
  }
}
