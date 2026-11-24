import 'package:intl/intl.dart';

/// Formatting utilities for money and dates.
class Formatters {
  Formatters._();

  static final _pesoFormat = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );

  static final _dateFormat = DateFormat('MMM d, y');
  static final _timeFormat = DateFormat('h:mm a');
  static final _dateTimeFormat = DateFormat('MMM d, y, h:mm a');

  /// Formats a double as Philippine peso, e.g. ₱1,234.00.
  static String peso(double amount) => _pesoFormat.format(amount);

  /// Formats a date, e.g. Nov 24, 2026.
  static String date(DateTime dt) => _dateFormat.format(dt);

  /// Formats a time, e.g. 3:30 PM.
  static String time(DateTime dt) => _timeFormat.format(dt);

  /// Formats a date and time, e.g. Nov 24, 2026, 3:30 PM.
  static String dateTime(DateTime dt) => _dateTimeFormat.format(dt);
}
