/// App-wide configuration flags.
class AppConfig {
  AppConfig._();

  /// When true, repositories use in-memory mock data instead of Firebase.
  static bool useMockData = true;

  /// Default delivery fee in pesos.
  static double defaultDeliveryFee = 30.0;

  /// When true, shows the student name in AppBar subtitle of every screen for proof screenshots.
  static bool showStudentTag = true;

  /// Student name shown when [showStudentTag] is true.
  static const String studentName = 'Airo S. Parondo';

  /// Whether the demo menu is enabled. Enabled by default for easy demo/screen jumping,
  /// and supports --dart-define=DEMO_MENU=true.
  static const bool demoMenuEnabled =
      bool.fromEnvironment('DEMO_MENU', defaultValue: true);
}
