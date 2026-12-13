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
}
