/// Currency formatting utilities for Indonesian Rupiah
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Format amount to full currency string (e.g., "Rp 1.000.000")
  static String format(double amount) {
    return "Rp ${amount.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), 
      (Match m) => '${m[1]}.'
    )}";
  }

  /// Format amount to compact currency string (e.g., "1jt", "500rb")
  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      return "Rp ${(amount / 1000000).toStringAsFixed(1)}jt";
    } else if (amount >= 1000) {
      return "Rp ${(amount / 1000).toStringAsFixed(0)}rb";
    }
    return "Rp ${amount.toInt()}";
  }

  /// Format amount with sign indicator
  static String formatWithSign(double amount, {bool showPositive = true}) {
    final formatted = format(amount.abs());
    if (amount < 0) {
      return "-$formatted";
    }
    return showPositive ? "+$formatted" : formatted;
  }
}
