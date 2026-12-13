import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:washnow/data/models/app_user.dart';
import 'package:washnow/data/repositories/mock_auth_repository.dart';
import 'package:washnow/data/services/permissions.dart';
import 'package:washnow/features/admin/admin_shell.dart';
import 'package:washnow/providers/auth_provider.dart';

void main() {
  group('UserRole.fromString', () {
    test('maps admin, cashier, and customer accurately (cashier never maps to customer)', () {
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('cashier'), UserRole.cashier);
      expect(UserRole.fromString('cashier'), isNot(UserRole.customer));
      expect(UserRole.fromString('customer'), UserRole.customer);
    });

    test('defaults safely to customer for null or unknown values', () {
      expect(UserRole.fromString(null), UserRole.customer);
      expect(UserRole.fromString(''), UserRole.customer);
      expect(UserRole.fromString('superadmin'), UserRole.customer);
    });
  });

  group('Permissions', () {
    test('customer can only book own orders', () {
      expect(Permissions.canBookOwnOrder(UserRole.customer), isTrue);
      expect(Permissions.canAccessAdminShell(UserRole.customer), isFalse);
      expect(Permissions.canViewAllOrders(UserRole.customer), isFalse);
      expect(Permissions.canViewInventory(UserRole.customer), isFalse);
    });

    test('cashier can handle walk-ins, weight, payment, and view-only inventory', () {
      expect(Permissions.canAccessAdminShell(UserRole.cashier), isTrue);
      expect(Permissions.canCreateWalkIn(UserRole.cashier), isTrue);
      expect(Permissions.canEditFinalWeight(UserRole.cashier), isTrue);
      expect(Permissions.canMarkPaid(UserRole.cashier), isTrue);
      expect(Permissions.canViewAllOrders(UserRole.cashier), isTrue);
      expect(Permissions.canViewSchedule(UserRole.cashier), isTrue);
      expect(Permissions.canViewCustomers(UserRole.cashier), isTrue);
      expect(Permissions.canViewInventory(UserRole.cashier), isTrue);

      expect(Permissions.canAdvanceOrderStatus(UserRole.cashier), isFalse);
      expect(Permissions.canManageServices(UserRole.cashier), isFalse);
      expect(Permissions.canManageInventory(UserRole.cashier), isFalse);
      expect(Permissions.canViewDashboardAndReports(UserRole.cashier), isFalse);
    });

    test('admin has full permissions', () {
      expect(Permissions.canAccessAdminShell(UserRole.admin), isTrue);
      expect(Permissions.canViewDashboardAndReports(UserRole.admin), isTrue);
      expect(Permissions.canAdvanceOrderStatus(UserRole.admin), isTrue);
      expect(Permissions.canManageServices(UserRole.admin), isTrue);
      expect(Permissions.canManageInventory(UserRole.admin), isTrue);
    });
  });

  testWidgets('AdminShell hides Dashboard, Services, and Sales Reports for cashier',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final authRepo = MockAuthRepository(
      initialUsers: const [
        AppUser(
          id: 'cashier-1',
          firstName: 'Ana',
          lastName: 'Cashier',
          mobile: '09170000001',
          email: 'cashier@example.com',
          role: UserRole.cashier,
        ),
      ],
      initialPasswords: const {'cashier@example.com': 'Password123'},
    );
    final auth = AuthProvider(authRepository: authRepo);
    await tester.runAsync(() => auth.login('cashier@example.com', 'Password123'));

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(
          home: AdminShell(child: Text('Orders Body')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open drawer on phone width
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('WashNow Cashier'), findsWidgets);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Services'), findsNothing);
    expect(find.text('Sales Reports'), findsNothing);
  });
}
