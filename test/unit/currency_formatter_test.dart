// Unit Tests for CurrencyFormatter
import 'package:flutter_test/flutter_test.dart';
import 'package:fibud/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    setUp(() {
      // Reset to default currency before each test
      CurrencyFormatter.setCurrency('IDR', 'Rp');
    });

    group('format()', () {
      test('formats zero correctly', () {
        expect(CurrencyFormatter.format(0), 'Rp 0');
      });

      test('formats small numbers correctly', () {
        expect(CurrencyFormatter.format(1), 'Rp 1');
        expect(CurrencyFormatter.format(99), 'Rp 99');
        expect(CurrencyFormatter.format(500), 'Rp 500');
      });

      test('formats thousands with dots', () {
        expect(CurrencyFormatter.format(1000), 'Rp 1.000');
        expect(CurrencyFormatter.format(12345), 'Rp 12.345');
        expect(CurrencyFormatter.format(999999), 'Rp 999.999');
      });

      test('formats millions correctly', () {
        expect(CurrencyFormatter.format(1000000), 'Rp 1.000.000');
        expect(CurrencyFormatter.format(1234567), 'Rp 1.234.567');
        expect(CurrencyFormatter.format(50000000), 'Rp 50.000.000');
      });

      test('handles negative numbers', () {
        expect(CurrencyFormatter.format(-1000), '-Rp 1.000');
        expect(CurrencyFormatter.format(-50000), '-Rp 50.000');
      });

      test('desimal ditampilkan, bukan dibuang', () {
        expect(CurrencyFormatter.format(1234.56), 'Rp 1.234,56');
        expect(CurrencyFormatter.format(-12.5), '-Rp 12,50');
        expect(CurrencyFormatter.format(999.999), 'Rp 1.000');
        expect(CurrencyFormatter.plain(12.5), '12.5');
        expect(CurrencyFormatter.plain(12500), '12500');
      });
    });

    group('formatCompact()', () {
      test('formats small numbers without suffix', () {
        expect(CurrencyFormatter.formatCompact(0), 'Rp 0');
        expect(CurrencyFormatter.formatCompact(500), 'Rp 500');
        expect(CurrencyFormatter.formatCompact(999), 'Rp 999');
      });

      test('formats thousands with rb suffix', () {
        expect(CurrencyFormatter.formatCompact(1000), 'Rp 1rb');
        expect(CurrencyFormatter.formatCompact(50000), 'Rp 50rb');
        expect(CurrencyFormatter.formatCompact(500000), 'Rp 500rb');
      });

      test('formats millions with jt suffix', () {
        expect(CurrencyFormatter.formatCompact(1000000), 'Rp 1.0jt');
        expect(CurrencyFormatter.formatCompact(2500000), 'Rp 2.5jt');
        expect(CurrencyFormatter.formatCompact(10000000), 'Rp 10.0jt');
      });
    });

    group('setCurrency()', () {
      test('changes currency symbol', () {
        CurrencyFormatter.setCurrency('USD', '\$');
        expect(CurrencyFormatter.symbol, '\$');
        expect(CurrencyFormatter.code, 'USD');
        expect(CurrencyFormatter.format(1000), '\$ 1.000');
      });

      test('supports multiple currencies', () {
        CurrencyFormatter.setCurrency('EUR', '€');
        expect(CurrencyFormatter.format(500), '€ 500');

        CurrencyFormatter.setCurrency('MYR', 'RM');
        expect(CurrencyFormatter.format(1000), 'RM 1.000');
      });
    });

    group('formatWithSign()', () {
      test('adds positive sign for positive numbers', () {
        final result = CurrencyFormatter.formatWithSign(1000, showPositive: true);
        expect(result, '+Rp 1.000');
      });

      test('adds negative sign for negative numbers', () {
        final result = CurrencyFormatter.formatWithSign(-1000);
        expect(result, '-Rp 1.000');
      });

      test('can hide positive sign', () {
        final result = CurrencyFormatter.formatWithSign(1000, showPositive: false);
        expect(result, 'Rp 1.000');
      });
    });
  });
}
