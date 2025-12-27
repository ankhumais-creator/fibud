// Widget test for FiBud App
// Note: Full integration tests require Hive mock setup
// This is a basic smoke test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import individual widgets to test them
import 'package:fibud/core/constants/app_colors.dart';
import 'package:fibud/core/utils/currency_formatter.dart';

void main() {
  group('Core Utilities Tests', () {
    test('CurrencyFormatter formats currency correctly', () {
      expect(CurrencyFormatter.format(1000000), 'Rp 1.000.000');
      expect(CurrencyFormatter.format(500), 'Rp 500');
      expect(CurrencyFormatter.format(1234567), 'Rp 1.234.567');
    });

    test('CurrencyFormatter formats compact currency correctly', () {
      expect(CurrencyFormatter.formatCompact(1000000), 'Rp 1.0jt');
      expect(CurrencyFormatter.formatCompact(500000), 'Rp 500rb');
      expect(CurrencyFormatter.formatCompact(500), 'Rp 500');
    });

    test('AppColors has correct color values', () {
      expect(AppColors.primary, const Color(0xFF6C5CE7));
      expect(AppColors.expense, const Color(0xFFFF7675));
      expect(AppColors.income, const Color(0xFF00B894));
      expect(AppColors.goalGold, const Color(0xFFFFD700));
    });

    test('AppColors getProgressColor returns correct colors', () {
      // At 0% progress, should be close to error color
      final colorAt0 = AppColors.getProgressColor(0.0);
      expect(colorAt0, AppColors.error);

      // At 100% progress, should be gold
      final colorAt100 = AppColors.getProgressColor(1.0);
      expect(colorAt100, AppColors.goalGold);
    });
  });
}
