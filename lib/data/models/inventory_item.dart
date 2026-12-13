/// Categories for DC Laundry shop supplies.
enum InventoryCategory {
  detergent,
  fabricConditioner,
  fragrance,
  bleachStain,
  packaging,
  other;

  String get label {
    switch (this) {
      case InventoryCategory.detergent:
        return 'Detergent';
      case InventoryCategory.fabricConditioner:
        return 'Fabric Conditioner';
      case InventoryCategory.fragrance:
        return 'Fragrance';
      case InventoryCategory.bleachStain:
        return 'Bleach / Stain';
      case InventoryCategory.packaging:
        return 'Packaging';
      case InventoryCategory.other:
        return 'Other';
    }
  }

  static InventoryCategory fromString(String? raw) {
    for (final value in InventoryCategory.values) {
      if (value.name == raw) return value;
    }
    return InventoryCategory.other;
  }
}

/// Measurement units for inventory items (no cross-unit conversions).
enum InventoryUnit {
  g,
  kg,
  ml,
  liters,
  pcs;

  String get label {
    switch (this) {
      case InventoryUnit.g:
        return 'g';
      case InventoryUnit.kg:
        return 'kg';
      case InventoryUnit.ml:
        return 'ml';
      case InventoryUnit.liters:
        return 'L';
      case InventoryUnit.pcs:
        return 'pcs';
    }
  }

  static InventoryUnit fromString(String? raw) {
    if (raw == 'L' || raw == 'liters') return InventoryUnit.liters;
    for (final value in InventoryUnit.values) {
      if (value.name == raw) return value;
    }
    return InventoryUnit.pcs;
  }
}

/// A tracked supply item in DC Laundry's inventory.
class InventoryItem {
  final String id;
  final String name;
  final InventoryCategory category;
  final InventoryUnit unit;
  final double currentStock;
  final double reorderLevel;
  final double? unitCost;
  final bool isActive;
  final DateTime createdAt;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.currentStock,
    required this.reorderLevel,
    this.unitCost,
    this.isActive = true,
    required this.createdAt,
  });

  InventoryItem copyWith({
    String? id,
    String? name,
    InventoryCategory? category,
    InventoryUnit? unit,
    double? currentStock,
    double? reorderLevel,
    double? Function()? unitCost,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      unitCost: unitCost != null ? unitCost() : this.unitCost,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
