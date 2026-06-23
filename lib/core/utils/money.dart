import 'package:intl/intl.dart';

/// Naira-aware money formatting.
///
/// Amounts are handled as [num] in major units (naira) with two-decimal kobo
/// precision, matching `numeric(14,2)` in the database.
abstract final class Money {
  static final NumberFormat _full = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  static final NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'en_NG',
    symbol: '₦',
  );

  /// e.g. `₦12,500.00`.
  static String format(num amount) => _full.format(amount);

  /// e.g. `₦12.5K` — for dense dashboard surfaces.
  static String compact(num amount) => _compact.format(amount);
}
