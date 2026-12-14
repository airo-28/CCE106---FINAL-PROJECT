/// Represents a user of the WashNow app.
class AppUser {
  final String id;
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;
  final UserRole role;
  final List<Address> savedAddresses;

  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
    required this.role,
    this.savedAddresses = const [],
  });

  String get fullName => '$firstName $lastName';

  AppUser copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? mobile,
    String? email,
    UserRole? role,
    List<Address>? savedAddresses,
  }) {
    return AppUser(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      role: role ?? this.role,
      savedAddresses: savedAddresses ?? this.savedAddresses,
    );
  }
}

enum UserRole {
  customer,
  cashier,
  admin;

  /// Maps a Firestore/JSON role string to [UserRole], defaulting safely to [customer].
  static UserRole fromString(String? raw) {
    switch (raw) {
      case 'admin':
        return UserRole.admin;
      case 'cashier':
        return UserRole.cashier;
      case 'customer':
      default:
        return UserRole.customer;
    }
  }
}

/// A saved address.
class Address {
  final String id;
  final String province;
  final String municipality;
  final String barangay;
  final String street;
  final String landmark;

  const Address({
    required this.id,
    this.province = '',
    this.municipality = '',
    this.barangay = '',
    this.street = '',
    this.landmark = '',
  });

  /// One-line display format.
  String get displayShort {
    final parts = <String>[];
    if (street.isNotEmpty) parts.add(street);
    if (barangay.isNotEmpty) parts.add('Brgy. $barangay');
    if (municipality.isNotEmpty) parts.add(municipality);
    return parts.join(', ');
  }

  String get displayFull {
    final parts = <String>[];
    if (street.isNotEmpty) parts.add(street);
    if (landmark.isNotEmpty) parts.add('Landmark: $landmark');
    if (barangay.isNotEmpty) parts.add('Brgy. $barangay');
    if (municipality.isNotEmpty) parts.add(municipality);
    if (province.isNotEmpty) parts.add(province);
    return parts.join(', ');
  }

  Address copyWith({
    String? id,
    String? province,
    String? municipality,
    String? barangay,
    String? street,
    String? landmark,
  }) {
    return Address(
      id: id ?? this.id,
      province: province ?? this.province,
      municipality: municipality ?? this.municipality,
      barangay: barangay ?? this.barangay,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
    );
  }
}
