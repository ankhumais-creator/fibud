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
  late Box<RecurringTransaction> _recurringBox;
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
  String get goalName => _goalName ?? '';
  double get goalTargetAmount => _goalTargetAmount;
  double get goalSavedAmount => _goalSavedAmount;
  double get goalProgress => _goalTargetAmount > 0 ? (_goalSavedAmount / _goalTargetAmount).clamp(0.0, 1.0) : 0.0;

  void updateGoal({String? name, double? target, double? saved}) {
    if (name != null) _goalName = name;
    if (target != null) _goalTargetAmount = target;
    if (saved != null) _goalSavedAmount = saved;
    
    _settingsBox.put('goalName', _goalName ?? '');
    _settingsBox.put('goalTarget', _goalTargetAmount);
    _settingsBox.put('goalSaved', _goalSavedAmount);
    notifyListeners();
  }

  void clearGoal() {
    _goalName = null;
    _goalTargetAmount = 0;
    _goalSavedAmount = 0;
    
    _settingsBox.put('goalName', '');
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
  List<RecurringTransaction> get recurringTransactions => _recurringBox.values.toList();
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
        return '${startOfWeek.day}-${endOfWeek.day} ${_getMonthName(_selectedDate.month)}';
      case DateFilterMode.custom:
        if (_customStartDate != null && _customEndDate != null) {
          return '${_customStartDate!.day}/${_customStartDate!.month} - ${_customEndDate!.day}/${_customEndDate!.month}';
        }
        return 'Pilih Tanggal';
    }
  }

  String get selectedMonthName {
    return '${_getMonthName(_selectedDate.month)} ${_selectedDate.year}';
  }

  String _getMonthName(int month) {
    const List<String> months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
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
    _recurringBox = await Hive.openBox<RecurringTransaction>('recurring');
    _settingsBox = await Hive.openBox('settings');

    // Load theme preference
    _isDark = _settingsBox.get('isDark', defaultValue: false);

    // Load goal data (empty string = no goal)
    final savedGoalName = _settingsBox.get('goalName', defaultValue: '');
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

    // Process recurring transactions on app start
    await processRecurringTransactions();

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
    final double income = filteredTransactions
        .where((t) => getCategoryByIdOrNull(t.categoryId)?.type == TransactionType.income)
        .fold(0, (sum, item) => sum + item.amount);
    final double expense = filteredTransactions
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
    final Map<String, double> data = {};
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

  // --- RECURRING TRANSACTION CRUD ---

  Future<void> addRecurring(RecurringTransaction recurring) async {
    await _recurringBox.put(recurring.id, recurring);
    notifyListeners();
  }

  Future<void> updateRecurring(RecurringTransaction recurring) async {
    await _recurringBox.put(recurring.id, recurring);
    notifyListeners();
  }

  Future<void> deleteRecurring(String id) async {
    await _recurringBox.delete(id);
    notifyListeners();
  }

  Future<void> toggleRecurringActive(String id) async {
    final recurring = _recurringBox.get(id);
    if (recurring != null) {
      recurring.isActive = !recurring.isActive;
      await recurring.save();
      notifyListeners();
    }
  }

  /// Process all due recurring transactions and generate actual transactions
  Future<int> processRecurringTransactions() async {
    int generatedCount = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var recurring in recurringTransactions) {
      if (!recurring.isActive) continue;
      if (recurring.endDate != null && today.isAfter(recurring.endDate!)) continue;

      // Generate transactions for all missed occurrences
      while (recurring.isDue()) {
        final nextDate = recurring.getNextOccurrence();
        
        // Create the transaction
        final tx = TransactionItem(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}_$generatedCount',
          amount: recurring.amount,
          date: nextDate,
          categoryId: recurring.categoryId,
          accountId: recurring.accountId,
          note: '[Auto] ${recurring.name}${recurring.note != null ? " - ${recurring.note}" : ""}',
        );
        
        await _transactionsBox.put(tx.id, tx);
        
        // Update lastGenerated
        recurring.lastGenerated = nextDate;
        await recurring.save();
        
        generatedCount++;
        
        // Safety limit to prevent infinite loops
        if (generatedCount > 100) break;
      }
    }

    if (generatedCount > 0) {
      notifyListeners();
    }
    
    return generatedCount;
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

    String csv = 'Tanggal;Akun;Kategori;Tipe;Nominal;Catatan\n';
    
    final sortedList = List<TransactionItem>.from(targetList);
    sortedList.sort((a, b) => b.date.compareTo(a.date));
    
    for (var tx in sortedList) {
      final cat = getCategoryByIdOrNull(tx.categoryId);
      final acc = accounts.firstWhere((a) => a.id == tx.accountId, orElse: () => accounts.first);
      
      if (cat == null) continue;
      
      final dateStr = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
      final typeStr = cat.type == TransactionType.expense ? 'Pengeluaran' : 'Pemasukan';
      final noteStr = (tx.note ?? '-').replaceAll(';', ','); 
      final amountStr = tx.amount.toInt().toString(); 
      
      csv += '$dateStr;$typeStr;${acc.name};${cat.name};$amountStr;$noteStr\n';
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

  // --- BACKUP & RESTORE ---

  /// Exports all data to a JSON string for backup
  String exportBackupData() {
    final backupData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'transactions': transactions.map((tx) => {
        'id': tx.id,
        'amount': tx.amount,
        'date': tx.date.toIso8601String(),
        'categoryId': tx.categoryId,
        'accountId': tx.accountId,
        'note': tx.note,
      }).toList(),
      'categories': categories.map((cat) => {
        'id': cat.id,
        'name': cat.name,
        'iconCodePoint': cat.icon.codePoint,
        'colorValue': cat.color.toARGB32(),
        'type': cat.type == TransactionType.expense ? 'expense' : 'income',
        'budget': cat.budget,
      }).toList(),
      'accounts': accounts.map((acc) => {
        'id': acc.id,
        'name': acc.name,
        'iconCodePoint': acc.icon.codePoint,
      }).toList(),
      'recurringTransactions': recurringTransactions.map((rec) => {
        'id': rec.id,
        'name': rec.name,
        'amount': rec.amount,
        'categoryId': rec.categoryId,
        'accountId': rec.accountId,
        'note': rec.note,
        'frequency': rec.frequency.index,
        'startDate': rec.startDate.toIso8601String(),
        'endDate': rec.endDate?.toIso8601String(),
        'lastGenerated': rec.lastGenerated.toIso8601String(),
        'isActive': rec.isActive,
      }).toList(),
      'settings': {
        'isDark': _isDark,
        'currencyCode': _currencyCode,
        'currencySymbol': _currencySymbol,
        'goalName': _goalName ?? '',
        'goalTarget': _goalTargetAmount,
        'goalSaved': _goalSavedAmount,
      },
    };
    
    // Convert to JSON string with indentation for readability
    return _jsonEncode(backupData);
  }

  String _jsonEncode(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    buffer.writeln('{');
    _writeJsonObject(buffer, data, 1);
    buffer.write('}');
    return buffer.toString();
  }

  void _writeJsonObject(StringBuffer buffer, Map<String, dynamic> data, int indent) {
    final entries = data.entries.toList();
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final key = entry.key;
      final value = entry.value;
      final comma = i < entries.length - 1 ? ',' : '';
      final spaces = '  ' * indent;
      
      if (value is Map<String, dynamic>) {
        buffer.writeln('$spaces"$key": {');
        _writeJsonObject(buffer, value, indent + 1);
        buffer.writeln('$spaces}$comma');
      } else if (value is List) {
        buffer.writeln('$spaces"$key": [');
        for (var j = 0; j < value.length; j++) {
          final item = value[j];
          final itemComma = j < value.length - 1 ? ',' : '';
          if (item is Map<String, dynamic>) {
            buffer.writeln('$spaces  {');
            _writeJsonObject(buffer, item, indent + 2);
            buffer.writeln('$spaces  }$itemComma');
          } else {
            buffer.writeln('$spaces  ${_jsonValue(item)}$itemComma');
          }
        }
        buffer.writeln('$spaces]$comma');
      } else {
        buffer.writeln('$spaces"$key": ${_jsonValue(value)}$comma');
      }
    }
  }

  String _jsonValue(dynamic value) {
    if (value == null) return 'null';
    if (value is String) return '"${value.replaceAll('"', '\\"').replaceAll('\n', '\\n')}"';
    if (value is bool) return value.toString();
    if (value is num) return value.toString();
    return '"$value"';
  }

  /// Imports data from a JSON backup string
  Future<bool> importBackupData(String jsonString) async {
    try {
      final data = _parseJson(jsonString);
      if (data == null) return false;

      // Import transactions
      final txList = data['transactions'] as List<dynamic>?;
      if (txList != null) {
        await _transactionsBox.clear();
        for (var txData in txList) {
          final tx = TransactionItem(
            id: txData['id'] as String,
            amount: (txData['amount'] as num).toDouble(),
            date: DateTime.parse(txData['date'] as String),
            categoryId: txData['categoryId'] as String,
            accountId: txData['accountId'] as String,
            note: txData['note'] as String?,
          );
          await _transactionsBox.put(tx.id, tx);
        }
      }

      final catList = data['categories'] as List<dynamic>?;
      if (catList != null) {
        await _categoriesBox.clear();
        for (var catData in catList) {
          final cat = Category(
            id: catData['id'] as String,
            name: catData['name'] as String,
            iconCodePoint: catData['iconCodePoint'] as int,
            colorValue: catData['colorValue'] as int,
            type: catData['type'] == 'expense' ? TransactionType.expense : TransactionType.income,
            budget: (catData['budget'] as num?)?.toDouble() ?? 0,
          );
          await _categoriesBox.put(cat.id, cat);
        }
      }

      // Import accounts
      final accList = data['accounts'] as List<dynamic>?;
      if (accList != null) {
        await _accountsBox.clear();
        for (var accData in accList) {
          final acc = Account(
            id: accData['id'] as String,
            name: accData['name'] as String,
            iconCodePoint: accData['iconCodePoint'] as int,
          );
          await _accountsBox.put(acc.id, acc);
        }
      }

      // Import recurring transactions
      final recList = data['recurringTransactions'] as List<dynamic>?;
      if (recList != null) {
        await _recurringBox.clear();
        for (var recData in recList) {
          final rec = RecurringTransaction(
            id: recData['id'] as String,
            name: recData['name'] as String,
            amount: (recData['amount'] as num).toDouble(),
            categoryId: recData['categoryId'] as String,
            accountId: recData['accountId'] as String,
            note: recData['note'] as String?,
            frequency: RecurringFrequency.values[recData['frequency'] as int],
            startDate: DateTime.parse(recData['startDate'] as String),
            endDate: recData['endDate'] != null 
                ? DateTime.parse(recData['endDate'] as String) 
                : null,
            lastGenerated: DateTime.parse(recData['lastGenerated'] as String),
            isActive: recData['isActive'] as bool? ?? true,
          );
          await _recurringBox.put(rec.id, rec);
        }
      }

      // Import settings
      final settings = data['settings'] as Map<String, dynamic>?;
      if (settings != null) {
        _isDark = settings['isDark'] as bool? ?? false;
        _currencyCode = settings['currencyCode'] as String? ?? 'IDR';
        _currencySymbol = settings['currencySymbol'] as String? ?? 'Rp';
        final goalName = settings['goalName'] as String? ?? '';
        _goalName = goalName.isEmpty ? null : goalName;
        _goalTargetAmount = (settings['goalTarget'] as num?)?.toDouble() ?? 0;
        _goalSavedAmount = (settings['goalSaved'] as num?)?.toDouble() ?? 0;

        await _settingsBox.put('isDark', _isDark);
        await _settingsBox.put('currencyCode', _currencyCode);
        await _settingsBox.put('currencySymbol', _currencySymbol);
        await _settingsBox.put('goalName', _goalName ?? '');
        await _settingsBox.put('goalTarget', _goalTargetAmount);
        await _settingsBox.put('goalSaved', _goalSavedAmount);
      }

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic>? _parseJson(String jsonString) {
    try {
      // Simple JSON parser for our backup format
      final trimmed = jsonString.trim();
      if (!trimmed.startsWith('{') || !trimmed.endsWith('}')) return null;
      
      // Use dart:convert for parsing
      return _parseJsonValue(trimmed) as Map<String, dynamic>?;
    } catch (e) {
      return null;
    }
  }

  dynamic _parseJsonValue(String value) {
    value = value.trim();
    if (value.startsWith('{')) {
      return _parseJsonObject(value);
    } else if (value.startsWith('[')) {
      return _parseJsonArray(value);
    } else if (value.startsWith('"')) {
      return value.substring(1, value.length - 1).replaceAll('\\n', '\n').replaceAll('\\"', '"');
    } else if (value == 'null') {
      return null;
    } else if (value == 'true') {
      return true;
    } else if (value == 'false') {
      return false;
    } else {
      return num.tryParse(value);
    }
  }

  Map<String, dynamic> _parseJsonObject(String json) {
    final result = <String, dynamic>{};
    var content = json.substring(1, json.length - 1).trim();
    
    while (content.isNotEmpty) {
      // Find key
      final keyStart = content.indexOf('"') + 1;
      final keyEnd = content.indexOf('"', keyStart);
      final key = content.substring(keyStart, keyEnd);
      
      // Find colon
      final colonIndex = content.indexOf(':', keyEnd);
      content = content.substring(colonIndex + 1).trim();
      
      // Find value
      String valueStr;
      int nextPos;
      
      if (content.startsWith('{')) {
        nextPos = _findMatchingBrace(content, '{', '}');
        valueStr = content.substring(0, nextPos + 1);
      } else if (content.startsWith('[')) {
        nextPos = _findMatchingBrace(content, '[', ']');
        valueStr = content.substring(0, nextPos + 1);
      } else if (content.startsWith('"')) {
        nextPos = _findStringEnd(content);
        valueStr = content.substring(0, nextPos + 1);
      } else {
        final commaIndex = content.indexOf(',');
        final braceIndex = content.indexOf('}');
        if (commaIndex == -1 || (braceIndex != -1 && braceIndex < commaIndex)) {
          nextPos = braceIndex == -1 ? content.length - 1 : braceIndex - 1;
        } else {
          nextPos = commaIndex - 1;
        }
        valueStr = content.substring(0, nextPos + 1).trim();
      }
      
      result[key] = _parseJsonValue(valueStr);
      
      content = content.substring(valueStr.length).trim();
      if (content.startsWith(',')) content = content.substring(1).trim();
    }
    
    return result;
  }

  List<dynamic> _parseJsonArray(String json) {
    final result = <dynamic>[];
    var content = json.substring(1, json.length - 1).trim();
    
    while (content.isNotEmpty) {
      String valueStr;
      int nextPos;
      
      if (content.startsWith('{')) {
        nextPos = _findMatchingBrace(content, '{', '}');
        valueStr = content.substring(0, nextPos + 1);
      } else if (content.startsWith('[')) {
        nextPos = _findMatchingBrace(content, '[', ']');
        valueStr = content.substring(0, nextPos + 1);
      } else if (content.startsWith('"')) {
        nextPos = _findStringEnd(content);
        valueStr = content.substring(0, nextPos + 1);
      } else {
        final commaIndex = content.indexOf(',');
        final bracketIndex = content.indexOf(']');
        if (commaIndex == -1 || (bracketIndex != -1 && bracketIndex < commaIndex)) {
          nextPos = bracketIndex == -1 ? content.length - 1 : bracketIndex - 1;
        } else {
          nextPos = commaIndex - 1;
        }
        valueStr = content.substring(0, nextPos + 1).trim();
      }
      
      result.add(_parseJsonValue(valueStr));
      
      content = content.substring(valueStr.length).trim();
      if (content.startsWith(',')) content = content.substring(1).trim();
    }
    
    return result;
  }

  int _findMatchingBrace(String str, String open, String close) {
    int count = 0;
    bool inString = false;
    for (var i = 0; i < str.length; i++) {
      if (str[i] == '"' && (i == 0 || str[i - 1] != '\\')) {
        inString = !inString;
      }
      if (!inString) {
        if (str[i] == open) count++;
        if (str[i] == close) count--;
        if (count == 0) return i;
      }
    }
    return str.length - 1;
  }

  int _findStringEnd(String str) {
    for (var i = 1; i < str.length; i++) {
      if (str[i] == '"' && str[i - 1] != '\\') return i;
    }
    return str.length - 1;
  }
}
