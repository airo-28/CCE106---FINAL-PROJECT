import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/features/auth/login_page.dart';
import 'package:washnow/features/auth/register_page.dart';
import 'package:washnow/features/customer/profile_page.dart';
import 'package:washnow/features/shared/shared.dart';
import 'package:washnow/providers/auth_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login shows the ripple hero, tagline, and clear error states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = AuthProvider(authRepository: MockAuthRepository());
    addTearDown(auth.dispose);

    await tester.pumpWidget(_wrap(const LoginPage(), auth));
    await tester.pumpAndSettle();

    final hero = find.byKey(const ValueKey('login-hero'));
    expect(hero, findsOneWidget);
    expect(
      find.descendant(of: hero, matching: find.text('WashNow')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.text('Fresh laundry from DC Laundry Tulunan'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: hero, matching: find.byType(CustomPaint)),
      findsWidgets,
    );

    final heroContainer = tester.widget<Container>(
      find.descendant(of: hero, matching: find.byType(Container)).first,
    );
    expect(
      (heroContainer.decoration! as BoxDecoration).gradient,
      AppGradients.brand,
    );

    // Login content is centered like Register, not pushed to the left edge.
    final heroClip = tester.widget<ClipRRect>(
      find.descendant(of: hero, matching: find.byType(ClipRRect)).first,
    );
    expect(heroClip.borderRadius, AppRadius.heroBottom);
    expect(AppRadius.hero, lessThan(AppRadius.card));
    expect(
      tester
          .getCenter(find.descendant(of: hero, matching: find.text('WashNow')))
          .dx,
      moreOrLessEquals(180, epsilon: 0.5),
    );
    expect(
      tester
          .getCenter(
            find.descendant(of: hero, matching: find.byType(WashNowLogo)),
          )
          .dx,
      moreOrLessEquals(180, epsilon: 0.5),
    );
    expect(
      tester
          .getCenter(
            find.descendant(
              of: hero,
              matching: find.text('Fresh laundry from DC Laundry Tulunan'),
            ),
          )
          .dx,
      moreOrLessEquals(180, epsilon: 0.5),
    );

    // Rounded inputs keep an obvious focus ring and error ring from the theme.
    final inputTheme = WashNowTheme.lightTheme.inputDecorationTheme;
    final focusedBorder = inputTheme.focusedBorder! as OutlineInputBorder;
    expect(focusedBorder.borderSide.color, AppColors.cobalt);
    expect(focusedBorder.borderSide.width, 1.5);
    final errorBorder = inputTheme.errorBorder! as OutlineInputBorder;
    expect(errorBorder.borderSide.color, AppColors.error);

    await tester.ensureVisible(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Register hero and gradient button fit at 360x640 and 412x915', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = AuthProvider(authRepository: MockAuthRepository());
    addTearDown(auth.dispose);

    for (final size in [const Size(360, 640), const Size(412, 915)]) {
      tester.view.physicalSize = size;

      await tester.pumpWidget(_wrap(const RegisterPage(), auth));
      await tester.pumpAndSettle();

      final hero = find.byKey(const ValueKey('register-hero'));
      expect(hero, findsOneWidget);
      expect(
        find.descendant(of: hero, matching: find.text('Join WashNow')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: hero,
          matching: find.text(
            'Book laundry pickups right to your doorstep in Tulunan.',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.byType(CustomPaint)),
        findsWidgets,
      );

      // Hero content is horizontally centered at both widths.
      expect(
        tester
            .getCenter(
              find.descendant(of: hero, matching: find.text('Join WashNow')),
            )
            .dx,
        moreOrLessEquals(size.width / 2, epsilon: 0.5),
      );
      expect(
        tester
            .getCenter(
              find.descendant(of: hero, matching: find.byType(WashNowLogo)),
            )
            .dx,
        moreOrLessEquals(size.width / 2, epsilon: 0.5),
      );

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.text('Complete Registration')).bottom,
        lessThanOrEqualTo(size.height),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Profile hero carries avatar, name, and contact at both sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final address = Address(
      id: 'address-1',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'Poblacion',
      street: '10 Rizal St',
      landmark: 'Municipal Hall',
    );
    final repository = MockAuthRepository(
      initialUsers: [
        AppUser(
          id: 'customer-1',
          firstName: 'Maria',
          lastName: 'Santos',
          mobile: '09171234567',
          email: 'maria@example.com',
          role: UserRole.customer,
          savedAddresses: [address],
        ),
      ],
      initialPasswords: const {'maria@example.com': 'Password123'},
    );
    final auth = AuthProvider(authRepository: repository);
    addTearDown(auth.dispose);
    await tester.runAsync(() => auth.login('maria@example.com', 'Password123'));

    for (final size in [const Size(360, 640), const Size(412, 915)]) {
      tester.view.physicalSize = size;

      await tester.pumpWidget(_wrap(const ProfilePage(), auth));
      await tester.pumpAndSettle();

      final hero = find.byKey(const ValueKey('profile-hero'));
      expect(hero, findsOneWidget);
      expect(
        tester
            .widget<ClipRRect>(
              find.descendant(of: hero, matching: find.byType(ClipRRect)).first,
            )
            .borderRadius,
        AppRadius.heroBottom,
      );
      expect(
        find.descendant(of: hero, matching: find.text('M')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('Maria Santos')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('maria@example.com')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('09171234567')),
        findsOneWidget,
      );
      expect(find.text('Saved Addresses'), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.text('Log Out')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(NavigationBar)).top),
      );
      expect(tester.takeException(), isNull);
    }
  });
}

Widget _wrap(Widget page, AuthProvider auth) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: MaterialApp(theme: WashNowTheme.lightTheme, home: page),
  );
}
