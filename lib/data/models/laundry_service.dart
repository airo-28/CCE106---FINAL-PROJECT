/// A laundry service offered by DC Laundry.
class LaundryService {
  final String id;
  final String name;
  final String description;
  final double rate;
  final ServiceUnit unit;
  final String iconKey;
  final bool isActive;

  const LaundryService({
    required this.id,
    required this.name,
    required this.description,
    required this.rate,
    required this.unit,
    this.iconKey = 'local_laundry_service',
    this.isActive = true,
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
  }) {
    return LaundryService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      rate: rate ?? this.rate,
      unit: unit ?? this.unit,
      iconKey: iconKey ?? this.iconKey,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum ServiceUnit { kg, piece }
