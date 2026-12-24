/// Currency formatting utilities with configurable currency
class CurrencyFormatter {
  CurrencyFormatter._();

  // Default currency settings (can be changed)
  static String _symbol = 'Rp';
  static String _code = 'IDR';

  /// Update the currency settings
  static void setCurrency(String code, String symbol) {
    _code = code;
    _symbol = symbol;
  }

  /// Get current currency symbol
  static String get symbol => _symbol;
  static String get code => _code;

  /// Format amount to full currency string (e.g., "Rp 1.000.000", "$ 12,50")
  static String format(double amount) {
    final parts = amount.abs().toStringAsFixed(2).split('.');
    final sign = amount < 0 ? '-' : '';
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return '$sign$_symbol $whole${parts[1] == '00' ? '' : ',${parts[1]}'}';
  }

  /// Angka polos untuk kolom isian dan CSV: tanpa ".0", desimalnya tidak dibuang.
  static String plain(double amount) =>
      amount == amount.truncateToDouble() ? amount.toStringAsFixed(0) : amount.toString();

  /// Format amount to compact currency string (e.g., "1jt", "500rb")
  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      return '$_symbol ${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '$_symbol ${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return '$_symbol ${amount.toInt()}';
  }

  /// Format amount with sign indicator
  static String formatWithSign(double amount, {bool showPositive = true}) {
    final formatted = format(amount.abs());
    if (amount < 0) {
      return '-$formatted';
    }
    return showPositive ? '+$formatted' : formatted;
  }
}
