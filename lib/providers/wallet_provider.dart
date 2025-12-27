import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/models.dart';

// Enum for date filter mode
enum DateFilterMode { monthly, weekly, custom }

class WalletProvider extends ChangeNotifier {
  // --- HIVE BOXES ---
  late Box<TransactionItem> _transactionsBox;
  late Box<Category> _categoriesBox;
  late Box<Account> _accountsBox;
  late Box _settingsBox;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // --- THEME STATE ---
  bool _isDark = false;
  bool get isDark => _isDark;

  // --- DATE FILTER STATE ---
  DateFilterMode _dateFilterMode = DateFilterMode.monthly;
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  DateFilterMode get dateFilterMode => _dateFilterMode;
  DateTime? get customStartDate => _customStartDate;
  DateTime? get customEndDate => _customEndDate;

  // --- CURRENCY STATE ---
  String _currencyCode = 'IDR';
  String _currencySymbol = 'Rp';
  
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  
  void setCurrency(String code, String symbol) {
    _currencyCode = code;
    _currencySymbol = symbol;
    _settingsBox.put('currencyCode', code);
    _settingsBox.put('currencySymbol', symbol);
    notifyListeners();
  }

  // --- GOAL STATE ---
  String? _goalName; // null means no goal
  double _goalTargetAmount = 0;
  double _goalSavedAmount = 0;

  bool get hasGoal => _goalName != null && _goalName!.isNotEmpty && _goalTargetAmount > 0;
  String get goalName => _goalName ?? "";
  double get goalTargetAmount => _goalTargetAmount;
  double get goalSavedAmount => _goalSavedAmount;
  double get goalProgress => _goalTargetAmount > 0 ? (_goalSavedAmount / _goalTargetAmount).clamp(0.0, 1.0) : 0.0;

  void updateGoal({String? name, double? target, double? saved}) {
    if (name != null) _goalName = name;
    if (target != null) _goalTargetAmount = target;
    if (saved != null) _goalSavedAmount = saved;
    
    _settingsBox.put('goalName', _goalName ?? "");
    _settingsBox.put('goalTarget', _goalTargetAmount);
    _settingsBox.put('goalSaved', _goalSavedAmount);
    notifyListeners();
  }

  void clearGoal() {
    _goalName = null;
    _goalTargetAmount = 0;
    _goalSavedAmount = 0;
    
    _settingsBox.put('goalName', "");
    _settingsBox.put('goalTarget', 0.0);
    _settingsBox.put('goalSaved', 0.0);
    notifyListeners();
  }

  void toggleTheme() {
    _isDark = !_isDark;
    _settingsBox.put('isDark', _isDark);
    notifyListeners();
  }

  // --- DATA GETTERS ---
  List<TransactionItem> get transactions => _transactionsBox.values.toList();
  List<Category> get categories => _categoriesBox.values.toList();
  List<Account> get accounts => _accountsBox.values.toList();
  
  DateTime _selectedDate = DateTime.now();
  String _selectedAccountId = 'all'; 

  String get selectedAccountId => _selectedAccountId;
  
  // Getter Monthly Transactions
  List<TransactionItem> get monthlyTransactions => filteredTransactions;
  
  // Getter Filtered Transactions based on current mode
  List<TransactionItem> get filteredTransactions {
    return transactions.where((tx) {
      final matchesDateFilter = _matchesDateFilter(tx.date);
      final sameAccount = _selectedAccountId == 'all' ? true : tx.accountId == _selectedAccountId;
      return matchesDateFilter && sameAccount;
    }).toList();
  }

  bool _matchesDateFilter(DateTime date) {
    switch (_dateFilterMode) {
      case DateFilterMode.monthly:
        return _isSameMonth(date);
      case DateFilterMode.weekly:
        return _isSameWeek(date);
      case DateFilterMode.custom:
        if (_customStartDate == null || _customEndDate == null) return _isSameMonth(date);
        return date.isAfter(_customStartDate!.subtract(const Duration(days: 1))) &&
               date.isBefore(_customEndDate!.add(const Duration(days: 1)));
    }
  }

  bool _isSameWeek(DateTime date) {
    final now = _selectedDate;
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
           date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  // Set date filter mode
  void setDateFilter(DateFilterMode mode, {DateTime? startDate, DateTime? endDate}) {
    _dateFilterMode = mode;
    if (mode == DateFilterMode.custom) {
      _customStartDate = startDate;
      _customEndDate = endDate;
    }
    notifyListeners();
  }

  // Get current filter label for UI
  String get dateFilterLabel {
    switch (_dateFilterMode) {
      case DateFilterMode.monthly:
        return selectedMonthName;
      case DateFilterMode.weekly:
        final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return "${startOfWeek.day}-${endOfWeek.day} ${_getMonthName(_selectedDate.month)}";
      case DateFilterMode.custom:
        if (_customStartDate != null && _customEndDate != null) {
          return "${_customStartDate!.day}/${_customStartDate!.month} - ${_customEndDate!.day}/${_customEndDate!.month}";
        }
        return "Pilih Tanggal";
    }
  }

  String get selectedMonthName {
    return "${_getMonthName(_selectedDate.month)} ${_selectedDate.year}";
  }

  String _getMonthName(int month) {
    const List<String> months = [
      "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ];
    return months[month - 1];
  }

  void changeMonth(int offset) {
    _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + offset);
    notifyListeners();
  }
  
  void selectAccount(String id) {
    _selectedAccountId = id;
    notifyListeners();
  }

  bool _isSameMonth(DateTime date) {
    return date.year == _selectedDate.year && date.month == _selectedDate.month;
  }

  // --- INITIALIZATION ---
  Future<void> init() async {
    _transactionsBox = await Hive.openBox<TransactionItem>('transactions');
    _categoriesBox = await Hive.openBox<Category>('categories');
    _accountsBox = await Hive.openBox<Account>('accounts');
    _settingsBox = await Hive.openBox('settings');

    // Load theme preference
    _isDark = _settingsBox.get('isDark', defaultValue: false);

    // Load goal data (empty string = no goal)
    final savedGoalName = _settingsBox.get('goalName', defaultValue: "");
    _goalName = savedGoalName.isEmpty ? null : savedGoalName;
    _goalTargetAmount = _settingsBox.get('goalTarget', defaultValue: 0.0);
    _goalSavedAmount = _settingsBox.get('goalSaved', defaultValue: 0.0);

    // Load currency settings
    _currencyCode = _settingsBox.get('currencyCode', defaultValue: 'IDR');
    _currencySymbol = _settingsBox.get('currencySymbol', defaultValue: 'Rp');

    // Initialize default data if empty
    if (_categoriesBox.isEmpty) {
      for (var cat in defaultCategories) {
        await _categoriesBox.put(cat.id, cat);
      }
    }

    if (_accountsBox.isEmpty) {
      for (var acc in defaultAccounts) {
        await _accountsBox.put(acc.id, acc);
      }
    }

    // NOTE: Dummy transactions disabled for production
    // Uncomment below to generate sample data for testing
    // if (_transactionsBox.isEmpty) {
    //   await _generateDummyTransactions();
    // }

    _isInitialized = true;
    notifyListeners();
  }

  // --- Calculations ---

  double get totalBalance {
    double income = filteredTransactions
        .where((t) => getCategoryByIdOrNull(t.categoryId)?.type == TransactionType.income)
        .fold(0, (sum, item) => sum + item.amount);
    double expense = filteredTransactions
        .where((t) => getCategoryByIdOrNull(t.categoryId)?.type == TransactionType.expense)
        .fold(0, (sum, item) => sum + item.amount);
    return income - expense;
  }

  double get totalExpense {
    return filteredTransactions
        .where((t) => getCategoryByIdOrNull(t.categoryId)?.type == TransactionType.expense)
        .fold(0, (sum, item) => sum + item.amount);
  }
  
  double get totalIncome {
    return filteredTransactions
        .where((t) => getCategoryByIdOrNull(t.categoryId)?.type == TransactionType.income)
        .fold(0, (sum, item) => sum + item.amount);
  }

  Map<String, double> getExpensePerCategory() {
    Map<String, double> data = {};
    for (var tx in filteredTransactions) {
      final cat = getCategoryByIdOrNull(tx.categoryId);
      if (cat != null && cat.type == TransactionType.expense) {
        if (!data.containsKey(tx.categoryId)) {
          data[tx.categoryId] = 0;
        }
        data[tx.categoryId] = data[tx.categoryId]! + tx.amount;
      }
    }
    return data;
  }

  // --- Helpers ---

  Category? getCategoryByIdOrNull(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Category getCategoryById(String id) {
    return categories.firstWhere((c) => c.id == id, orElse: () => categories.first);
  }

  // --- TRANSACTION CRUD ---

  Future<void> addTransaction(TransactionItem item) async {
    await _transactionsBox.put(item.id, item);
    notifyListeners();
  }

  Future<void> removeTransaction(String id) async {
    await _transactionsBox.delete(id);
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionItem newItem) async {
    await _transactionsBox.put(newItem.id, newItem);
    notifyListeners();
  }

  // --- CATEGORY CRUD ---

  Future<void> setCategoryBudget(String categoryId, double budget) async {
    final cat = getCategoryByIdOrNull(categoryId);
    if (cat != null) {
      final updated = cat.copyWith(budget: budget);
      await _categoriesBox.put(categoryId, updated);
      notifyListeners();
    }
  }

  Future<void> addCategory(Category category) async {
    await _categoriesBox.put(category.id, category);
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    await _categoriesBox.put(category.id, category);
    notifyListeners();
  }

  Future<bool> deleteCategory(String id) async {
    final isInUse = transactions.any((tx) => tx.categoryId == id);
    if (isInUse) return false; 
    await _categoriesBox.delete(id);
    notifyListeners();
    return true;
  }

  // --- ACCOUNT CRUD ---

  Future<void> addAccount(Account account) async {
    await _accountsBox.put(account.id, account);
    notifyListeners();
  }

  Future<void> updateAccount(Account account) async {
    await _accountsBox.put(account.id, account);
    notifyListeners();
  }

  Future<bool> deleteAccount(String id) async {
    // Prevent deletion if only 1 account left
    if (accounts.length <= 1) return false;
    // Prevent deletion if account is in use
    final isInUse = transactions.any((tx) => tx.accountId == id);
    if (isInUse) return false;
    await _accountsBox.delete(id);
    // Reset selection if deleted account was selected
    if (_selectedAccountId == id) {
      _selectedAccountId = 'all';
    }
    notifyListeners();
    return true;
  }
  
  // --- CSV GENERATOR ---
  
  List<TransactionItem> _getTransactionsForMonth(DateTime date) {
    return transactions.where((tx) {
      return tx.date.year == date.year && tx.date.month == date.month;
    }).toList();
  }

  String generateCSV({DateTime? specificMonth}) {
    List<TransactionItem> targetList;
    
    if (specificMonth != null) {
      targetList = _getTransactionsForMonth(specificMonth);
    } else {
      targetList = filteredTransactions;
    }

    String csv = "Tanggal;Akun;Kategori;Tipe;Nominal;Catatan\n";
    
    final sortedList = List<TransactionItem>.from(targetList);
    sortedList.sort((a, b) => b.date.compareTo(a.date));
    
    for (var tx in sortedList) {
      final cat = getCategoryByIdOrNull(tx.categoryId);
      final acc = accounts.firstWhere((a) => a.id == tx.accountId, orElse: () => accounts.first);
      
      if (cat == null) continue;
      
      final dateStr = "${tx.date.day}/${tx.date.month}/${tx.date.year}";
      final typeStr = cat.type == TransactionType.expense ? "Pengeluaran" : "Pemasukan";
      final noteStr = (tx.note ?? "-").replaceAll(';', ','); 
      final amountStr = tx.amount.toInt().toString(); 
      
      csv += "$dateStr;$typeStr;${acc.name};${cat.name};$amountStr;$noteStr\n";
    }
    return csv;
  }

  List<TransactionItem> searchTransactions(String query) {
    if (query.isEmpty) return [];
    final lowerQuery = query.toLowerCase();
    return transactions.where((tx) {
      final cat = getCategoryByIdOrNull(tx.categoryId);
      final catName = cat?.name.toLowerCase() ?? '';
      final note = tx.note?.toLowerCase() ?? '';
      final amount = tx.amount.toInt().toString();
      final acc = accounts.firstWhere((a) => a.id == tx.accountId, orElse: () => accounts.first);
      final accName = acc.name.toLowerCase();
      return catName.contains(lowerQuery) || note.contains(lowerQuery) || accName.contains(lowerQuery) || amount.contains(lowerQuery);
    }).toList();
  }
}