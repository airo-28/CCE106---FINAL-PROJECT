import '../models/laundry_order.dart';
import '../../core/config.dart';

/// Plain Dart business rules for pricing, status transitions, and scheduling.
/// Testable without Flutter.
class BusinessRules {
  BusinessRules._();

  // --- Pricing ---

  /// Calculates the subtotal: rate × effective quantity.
  static double subtotal(double rate, double quantity) => rate * quantity;

  /// Returns the delivery fee if return method is delivery, else 0.
  static double deliveryFee(ReturnMethod returnMethod) {
    return returnMethod == ReturnMethod.delivery
        ? AppConfig.defaultDeliveryFee
        : 0.0;
  }

  /// Calculates the order total.
  static double total(double rate, double quantity, ReturnMethod returnMethod) {
    return subtotal(rate, quantity) + deliveryFee(returnMethod);
  }

  // --- Status transitions ---

  /// Returns whether moving from [current] to [target] is valid.
  /// Status can only move forward one step at a time.
  static bool canTransition(OrderStatus current, OrderStatus target) {
    return current.next == target;
  }

  /// Returns the next valid status, or null if at the end.
  static OrderStatus? nextStatus(OrderStatus current) => current.next;

  // --- Schedule validation ---

  /// Returns true if the given date is not in the past.
  static bool isDateValid(DateTime date) {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final selected = DateTime(date.year, date.month, date.day);
    return !selected.isBefore(today);
  }

  /// Returns true if the schedule (date + time) is not in the past.
  /// If the date is today, the time must be in the future.
  static bool isScheduleValid(DateTime scheduledAt) {
    return scheduledAt.isAfter(DateTime.now());
  }

  /// Returns an error message if the schedule is invalid, or null if OK.
  static String? validateSchedule(DateTime? scheduledAt) {
    if (scheduledAt == null) return 'Please select a date and time';
    if (!isDateValid(scheduledAt)) return 'Date cannot be in the past';
    if (!isScheduleValid(scheduledAt)) {
      return 'The selected time has already passed';
    }
    return null;
  }
}
