import '../models/app_user.dart';

/// Role-based capability checks enforced in UI and mirrored in `firestore.rules`.
class Permissions {
  Permissions._();

  static bool canAccessAdminShell(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canViewDashboardAndReports(UserRole role) =>
      role == UserRole.admin;

  static bool canViewAllOrders(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canCreateWalkIn(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canEditFinalWeight(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canMarkPaid(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canAdvanceOrderStatus(UserRole role) => role == UserRole.admin;

  static bool canViewSchedule(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canViewCustomers(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canManageServices(UserRole role) => role == UserRole.admin;

  static bool canViewInventory(UserRole role) =>
      role == UserRole.admin || role == UserRole.cashier;

  static bool canManageInventory(UserRole role) => role == UserRole.admin;

  static bool canBookOwnOrder(UserRole role) => role == UserRole.customer;
}
