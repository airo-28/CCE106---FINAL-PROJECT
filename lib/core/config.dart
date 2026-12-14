/// App-wide configuration flags.
class AppConfig {
  AppConfig._();

  /// When true, repositories use in-memory mock data instead of Firebase.
  static bool useMockData = false;

  /// Default delivery fee in pesos.
  static double defaultDeliveryFee = 30.0;

  /// When true, shows the student name in AppBar subtitle of every screen for proof screenshots.
  static bool showStudentTag = false;

  /// Student name shown when [showStudentTag] is true.
  static const String studentName = 'Airo S. Parondo';

  // Fixed service area. DC Laundry only serves Tulunan, Cotabato
  // (North Cotabato). Names and PSGC codes were taken from the PSGC data the
  // app already uses: the bundled asset lists the province as
  // "Cotabato (North Cotabato)" while the PSGC API lists it as "Cotabato";
  // both share code 124700000 and Tulunan is 124714000 in both sources.
  static const String serviceProvinceName = 'Cotabato';
  static const String serviceProvinceDisplayName = 'Cotabato (North Cotabato)';
  static const String serviceProvinceCode = '124700000';
  static const String serviceMunicipalityName = 'Tulunan';
  static const String serviceMunicipalityCode = '124714000';
}
