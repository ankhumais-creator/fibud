import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

/// Provider for goal management
class GoalProvider extends ChangeNotifier {
  late Box _settingsBox;
  bool _isInitialized = false;
  
  // Goal state
  String? _goalName;
  double _goalTargetAmount = 0;
  double _goalSavedAmount = 0;
  
  bool get isInitialized => _isInitialized;
  bool get hasGoal => _goalName != null && _goalName!.isNotEmpty && _goalTargetAmount > 0;
  String get goalName => _goalName ?? '';
  double get goalTargetAmount => _goalTargetAmount;
  double get goalSavedAmount => _goalSavedAmount;
  double get goalProgress => _goalTargetAmount > 0 
      ? (_goalSavedAmount / _goalTargetAmount).clamp(0.0, 1.0) 
      : 0.0;
  
  /// Initialize the provider
  Future<void> init() async {
    _settingsBox = await Hive.openBox('settings');
    
    // Load saved goal data
    final savedGoalName = _settingsBox.get('goalName', defaultValue: '');
    _goalName = savedGoalName.isEmpty ? null : savedGoalName;
    _goalTargetAmount = _settingsBox.get('goalTarget', defaultValue: 0.0);
    _goalSavedAmount = _settingsBox.get('goalSaved', defaultValue: 0.0);
    
    _isInitialized = true;
    notifyListeners();
  }
  
  /// Update goal properties
  void updateGoal({String? name, double? target, double? saved}) {
    if (name != null) _goalName = name;
    if (target != null) _goalTargetAmount = target;
    if (saved != null) _goalSavedAmount = saved;
    
    _settingsBox.put('goalName', _goalName ?? '');
    _settingsBox.put('goalTarget', _goalTargetAmount);
    _settingsBox.put('goalSaved', _goalSavedAmount);
    notifyListeners();
  }
  
  /// Add amount to saved
  void addSaved(double amount) {
    _goalSavedAmount += amount;
    _settingsBox.put('goalSaved', _goalSavedAmount);
    notifyListeners();
  }
  
  /// Clear goal
  void clearGoal() {
    _goalName = null;
    _goalTargetAmount = 0;
    _goalSavedAmount = 0;
    
    _settingsBox.put('goalName', '');
    _settingsBox.put('goalTarget', 0.0);
    _settingsBox.put('goalSaved', 0.0);
    notifyListeners();
  }
}
