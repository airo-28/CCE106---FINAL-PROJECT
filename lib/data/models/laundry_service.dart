/// Basis for deducting a consumable when an order moves to Washing.
enum ConsumableBasis {
  perServiceUnit,
  perOrder;

  String get label {
    switch (this) {
      case ConsumableBasis.perServiceUnit:
        return 'Per kg / piece';
      case ConsumableBasis.perOrder:
        return 'Per order';
    }
  }

  static ConsumableBasis fromString(String? raw) {
    return raw == 'perOrder'
        ? ConsumableBasis.perOrder
        : ConsumableBasis.perServiceUnit;
  }
}

/// Links a [LaundryService] to an [InventoryItem] consumed per wash.
class ServiceConsumable {
  final String itemId;
  final double quantity;
  final ConsumableBasis basis;

  const ServiceConsumable({
    required this.itemId,
    required this.quantity,
    this.basis = ConsumableBasis.perServiceUnit,
  });

  ServiceConsumable copyWith({
    String? itemId,
    double? quantity,
    ConsumableBasis? basis,
  }) {
    return ServiceConsumable(
      itemId: itemId ?? this.itemId,
      quantity: quantity ?? this.quantity,
      basis: basis ?? this.basis,
    );
  }
}

/// A laundry service offered by DC Laundry.
class LaundryService {
  final String id;
  final String name;
  final String description;
  final double rate;
  final ServiceUnit unit;
  final String iconKey;
  final bool isActive;
  final List<ServiceConsumable> consumables;

  const LaundryService({
    required this.id,
    required this.name,
    required this.description,
    required this.rate,
    required this.unit,
    this.iconKey = 'local_laundry_service',
    this.isActive = true,
    this.consumables = const [],
  });

  String get unitLabel => unit == ServiceUnit.kg ? 'kg' : 'piece';

  LaundryService copyWith({
    String? id,
    String? name,
    String? description,
    double? rate,
    ServiceUnit? unit,
    String? iconKey,
    bool? isActive,
    List<ServiceConsumable>? consumables,
  }) {
    return LaundryService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      rate: rate ?? this.rate,
      unit: unit ?? this.unit,
      iconKey: iconKey ?? this.iconKey,
      isActive: isActive ?? this.isActive,
      consumables: consumables ?? this.consumables,
    );
  }
}

enum ServiceUnit { kg, piece }
