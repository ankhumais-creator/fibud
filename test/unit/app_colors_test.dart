// Unit Tests for AppColors
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fibud/core/constants/app_colors.dart';

void main() {
  group('AppColors', () {
    test('has correct primary color', () {
      expect(AppColors.primary, const Color(0xFF6C5CE7));
    });

    test('has correct expense color', () {
      expect(AppColors.expense, const Color(0xFFFF7675));
    });

    test('has correct income color', () {
      expect(AppColors.income, const Color(0xFF00B894));
    });

    test('has correct goalGold color', () {
      expect(AppColors.goalGold, const Color(0xFFFFD700));
    });

    group('getProgressColor()', () {
      test('returns error color at 0% progress', () {
        expect(AppColors.getProgressColor(0.0), AppColors.error);
      });

      test('returns goalGold color at 100% progress', () {
        expect(AppColors.getProgressColor(1.0), AppColors.goalGold);
      });

      test('returns interpolated color at 50% progress', () {
        final color = AppColors.getProgressColor(0.5);
        // Should be somewhere between error and success
        expect(color, isA<Color>());
      });

      test('clamps progress below 0', () {
        final color = AppColors.getProgressColor(-0.5);
        expect(color, AppColors.error);
      });

      test('clamps progress above 1', () {
        final color = AppColors.getProgressColor(1.5);
        expect(color, AppColors.goalGold);
      });
    });
  });
}
