import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:washnow/core/config.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/repositories.dart';
import 'package:washnow/data/services/psgc_service.dart';
import 'package:washnow/features/auth/register_page.dart';
import 'package:washnow/features/customer/pickup_delivery_page.dart';
import 'package:washnow/features/customer/profile_page.dart';
import 'package:washnow/providers/auth_provider.dart';
import 'package:washnow/providers/order_draft_provider.dart';
import 'package:washnow/providers/services_provider.dart';

const _barangayCache = {
  'psgc_barangays_124714000':
      '['
      '{"code":"124714001","name":"Bagumbayan"},'
      '{"code":"124714002","name":"Banayal"},'
      '{"code":"124714003","name":"Batang"}'
      ']',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(Map.of(_barangayCache));
    PSGCService.clearCache();
  });

  group('service area matches the PSGC data', () {
    test('bundled snapshot uses the codes and names in AppConfig', () async {
      final raw = await rootBundle.loadString(PSGCService.snapshotPath);
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final province = data['province'] as Map<String, dynamic>;
      expect(province['code'], AppConfig.serviceProvinceCode);
      expect(province['name'], AppConfig.serviceProvinceDisplayName);

      final tulunan = (data['municipalities'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .firstWhere((m) => m['name'] == 'Tulunan');
      expect(tulunan['code'], AppConfig.serviceMunicipalityCode);
    });

    test(
      'province resolves for both PSGC spellings and never South Cotabato',
      () {
        expect(
          PSGCService.findServiceProvince([
            const PSGCItem(code: '126300000', name: 'South Cotabato'),
            const PSGCItem(code: '124700000', name: 'Cotabato'),
          ])?.name,
          'Cotabato',
        );
        expect(
          PSGCService.findServiceProvince([
            const PSGCItem(
              code: '124700000',
              name: 'Cotabato (North Cotabato)',
            ),
          ])?.code,
          AppConfig.serviceProvinceCode,
        );
        expect(
          PSGCService.findServiceProvince([
            const PSGCItem(code: '124700000', name: 'North Cotabato'),
          ])?.name,
          'North Cotabato',
        );
        expect(
          PSGCService.findServiceProvince([
            const PSGCItem(code: '126300000', name: 'South Cotabato'),
          ]),
          isNull,
        );
      },
    );

    test('Tulunan resolves and only Tulunan counts as the service area', () {
      expect(
        PSGCService.findServiceMunicipality([
          const PSGCItem(code: '124701000', name: 'Alamada'),
          const PSGCItem(code: '124714000', name: 'Tulunan'),
        ])?.code,
        AppConfig.serviceMunicipalityCode,
      );
      expect(
        PSGCService.findServiceMunicipality([
          const PSGCItem(code: 'generated', name: 'Tulunan'),
        ])?.name,
        'Tulunan',
      );
      expect(
        PSGCService.findServiceMunicipality([
          const PSGCItem(code: '124704000', name: 'City of Kidapawan'),
        ]),
        isNull,
      );

      expect(
        PSGCService.isServiceAreaAddress(
          'Cotabato (North Cotabato)',
          'Tulunan',
        ),
        isTrue,
      );
      expect(PSGCService.isServiceAreaAddress('Cotabato', 'Tulunan'), isTrue);
      expect(
        PSGCService.isServiceAreaAddress('South Cotabato', 'Tulunan'),
        isFalse,
      );
      expect(
        PSGCService.isServiceAreaAddress('Cotabato', 'Kidapawan'),
        isFalse,
      );
    });

    test('barangays are loaded for Tulunan only', () async {
      final barangays = await PSGCService.getServiceAreaBarangays();
      expect(barangays.map((b) => b.name), contains('Bagumbayan'));
      expect(barangays.map((b) => b.code), contains('124714001'));
    });
  });

  testWidgets('Register fixes province and municipality and fits at 360x640', (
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

    await tester.pumpWidget(_wrap(const RegisterPage(), auth));
    await tester.pumpAndSettle();

    final province = find.byKey(const ValueKey('service-area-province'));
    final municipality = find.byKey(
      const ValueKey('service-area-municipality'),
    );
    expect(province, findsOneWidget);
    expect(municipality, findsOneWidget);
    expect(
      find.descendant(
        of: province,
        matching: find.text(AppConfig.serviceProvinceDisplayName),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: municipality, matching: find.text('Tulunan')),
      findsOneWidget,
    );

    // No province or municipality pickers remain, and the barangay list is
    // Tulunan's own list.
    expect(find.text('Municipality / City'), findsNothing);
    final barangayField = find.byType(DropdownButtonFormField<PSGCItem>);
    expect(barangayField, findsOneWidget);
    expect(find.text('Bagumbayan'), findsOneWidget);

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile address sheet saves the fixed service area', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = MockAuthRepository(
      initialUsers: [
        const AppUser(
          id: 'customer-1',
          firstName: 'Maria',
          lastName: 'Santos',
          mobile: '09171234567',
          email: 'maria@example.com',
          role: UserRole.customer,
        ),
      ],
      initialPasswords: const {'maria@example.com': 'Password123'},
    );
    final auth = AuthProvider(authRepository: repository);
    addTearDown(auth.dispose);
    await tester.runAsync(() => auth.login('maria@example.com', 'Password123'));

    await tester.pumpWidget(_wrap(const ProfilePage(), auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Address'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('service-area-province')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('service-area-province')),
        matching: find.text(AppConfig.serviceProvinceDisplayName),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('service-area-municipality')),
        matching: find.text('Tulunan'),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), '10 Rizal St');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Near Municipal Hall',
    );
    await tester.ensureVisible(find.text('Save Address'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Address'));
    await tester.pumpAndSettle();

    final saved = auth.currentUser!.savedAddresses.single;
    expect(saved.province, AppConfig.serviceProvinceDisplayName);
    expect(saved.municipality, AppConfig.serviceMunicipalityName);
    expect(saved.barangay, 'Bagumbayan');
    expect(saved.street, '10 Rizal St');
    expect(saved.landmark, 'Near Municipal Hall');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pickup add-new address form is Tulunan-only at 360x640', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final auth = AuthProvider(authRepository: MockAuthRepository());
    final draft = OrderDraftProvider();
    final servicesRepository = MockServicesRepository(
      initialServices: const [
        LaundryService(
          id: 'service-1',
          name: 'Wash & Fold',
          description: 'Everyday wash and fold',
          rate: 50,
          unit: ServiceUnit.kg,
        ),
      ],
    );
    final services = ServicesProvider(servicesRepository: servicesRepository);
    addTearDown(() {
      auth.dispose();
      draft.dispose();
      services.dispose();
      servicesRepository.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<OrderDraftProvider>.value(value: draft),
          ChangeNotifierProvider<ServicesProvider>.value(value: services),
        ],
        child: MaterialApp(
          theme: WashNowTheme.lightTheme,
          home: const PickupDeliveryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save and Use Address'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('service-area-province')),
        matching: find.text(AppConfig.serviceProvinceDisplayName),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('service-area-municipality')),
        matching: find.text('Tulunan'),
      ),
      findsOneWidget,
    );
    expect(find.text('Bagumbayan'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<PSGCItem>), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _wrap(Widget page, AuthProvider auth) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: MaterialApp(theme: WashNowTheme.lightTheme, home: page),
  );
}
