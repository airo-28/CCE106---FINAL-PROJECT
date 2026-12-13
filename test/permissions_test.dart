import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/data/models/app_user.dart';
import 'package:washnow/data/services/permissions.dart';

void main() {
  group('UserRole.fromString', () {
    test('maps admin, cashier, and customer accurately', () {
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('cashier'), UserRole.cashier);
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
}
