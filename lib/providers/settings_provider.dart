import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../core/utils/currency_formatter.dart';

/// Provider for app settings: theme, currency, date filter
class SettingsProvider extends ChangeNotifier {
  late Box _settingsBox;
  bool _isInitialized = false;
  
  // Theme state
  bool _isDark = false;
  bool get isDark => _isDark;
  
  // Currency state
  String _currencyCode = 'IDR';
  String _currencySymbol = 'Rp';
  
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  
  bool get isInitialized => _isInitialized;
  
  /// Initialize the provider
  Future<void> init() async {
    _settingsBox = await Hive.openBox('settings');
    
    // Load saved preferences
    _isDark = _settingsBox.get('isDark', defaultValue: false);
    _currencyCode = _settingsBox.get('currencyCode', defaultValue: 'IDR');
    _currencySymbol = _settingsBox.get('currencySymbol', defaultValue: 'Rp');
    
    // Update CurrencyFormatter
    CurrencyFormatter.setCurrency(_currencyCode, _currencySymbol);
    
    _isInitialized = true;
    notifyListeners();
  }
  
  /// Toggle theme between light and dark
  void toggleTheme() {
    _isDark = !_isDark;
    _settingsBox.put('isDark', _isDark);
    notifyListeners();
  }
  
  /// Set theme explicitly
  void setTheme(bool isDark) {
    _isDark = isDark;
    _settingsBox.put('isDark', _isDark);
    notifyListeners();
  }
  
  /// Update currency settings
  void setCurrency(String code, String symbol) {
    _currencyCode = code;
    _currencySymbol = symbol;
    _settingsBox.put('currencyCode', code);
    _settingsBox.put('currencySymbol', symbol);
    CurrencyFormatter.setCurrency(code, symbol);
    notifyListeners();
  }
}
