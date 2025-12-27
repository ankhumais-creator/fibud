// Core color constants for the FiBud app
import 'package:flutter/material.dart';

/// Application color palette
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryDark = Color(0xFF2D3436);
  
  // Accent colors
  static const Color accent = Color(0xFF6C5CE7);
  static const Color accentSecondary = Color(0xFF74B9FF);
  
  // Transaction colors
  static const Color expense = Color(0xFFFF7675);
  static const Color income = Color(0xFF00B894);
  
  // Goal colors
  static const Color goalGold = Color(0xFFFFD700);
  static const Color goalOrange = Color(0xFFFFA500);
  
  // Status colors
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFFFA500);
  static const Color error = Color(0xFFFF7675);
  
  // Neutral colors
  static const Color lightBackground = Color(0xFFF8F9FD);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
  static const Color darkCardAlt = Color(0xFF2D3436);
  static const Color darkBorder = Color(0xFF2C2C2C);
  
  // Progress gradient colors
  static Color getProgressColor(double progress) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    if (clampedProgress >= 1.0) return goalGold;
    if (clampedProgress <= 0.0) return error;
    return Color.lerp(error, success, clampedProgress) ?? success;
  }
  
  static Color getProgressColorLight(double progress) {
    if (progress >= 1.0) return goalOrange;
    return Color.lerp(const Color(0xFFFFE66D), success, progress) ?? success;
  }
}
