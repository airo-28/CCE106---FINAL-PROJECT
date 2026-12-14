import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/app.dart';
import 'package:washnow/core/config.dart';
import 'package:washnow/features/auth/login_page.dart';

void main() {
  setUp(() {
    AppConfig.useMockData = true;
  });

  tearDown(() {
    AppConfig.useMockData = false;
  });

  testWidgets(
    'App opens, waits through loading splash, and reaches Login page',
    (tester) async {
      await tester.pumpWidget(const WashNowApp());

      // Advance through the splash timer (2500 ms) and animation
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();

      // Verify it reaches the Login page
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.text('WashNow'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text('Demo accounts'), findsNothing);
    },
  );
}
