/// Types of inventory stock movements in the append-only ledger.
enum StockMovementType {
  restock,
  usage,
  adjustment,
  waste;

  String get label {
    switch (this) {
      case StockMovementType.restock:
        return 'Restock';
      case StockMovementType.usage:
        return 'Usage';
      case StockMovementType.adjustment:
        return 'Adjustment';
      case StockMovementType.waste:
        return 'Waste';
    }
  }

  static StockMovementType fromString(String? raw) {
    for (final value in StockMovementType.values) {
      if (value.name == raw) return value;
    }
    return StockMovementType.adjustment;
  }
}

/// An append-only stock movement record for an [InventoryItem].
class StockMovement {
  final String id;
  final String itemId;
  final StockMovementType type;
  final double quantityChange;
  final String note;
  final String? orderId;
  final String? orderNo;
  final String createdBy;
  final DateTime createdAt;

  const StockMovement({
    required this.id,
    required this.itemId,
    required this.type,
    required this.quantityChange,
    this.note = '',
    this.orderId,
    this.orderNo,
    required this.createdBy,
    required this.createdAt,
  });
}
