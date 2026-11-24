/// App-wide configuration flags.
class AppConfig {
  AppConfig._();

  /// When true, repositories use in-memory mock data instead of Firebase.
  static bool useMockData = true;

  /// Default delivery fee in pesos.
  static double defaultDeliveryFee = 30.0;

  /// When true, shows the student name in AppBar subtitle for proof screenshots.
  static bool showStudentTag = false;

  /// Student name shown when [showStudentTag] is true.
  static const String studentName = '';

  /// Whether the demo menu is enabled (set via --dart-define=DEMO_MENU=true).
  static const bool demoMenuEnabled =
      bool.fromEnvironment('DEMO_MENU', defaultValue: false);
}
