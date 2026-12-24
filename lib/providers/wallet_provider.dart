import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/models.dart';
import '../services/cadangan.dart';
import '../core/utils/currency_formatter.dart';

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

  bool _matchesDateFilter(DateTime waktu) {
    final date = DateUtils.dateOnly(waktu);
    switch (_dateFilterMode) {
      case DateFilterMode.monthly:
        return _isSameMonth(date);
      case DateFilterMode.weekly:
        return _isSameWeek(date);
      case DateFilterMode.custom:
        if (_customStartDate == null || _customEndDate == null) return _isSameMonth(date);
        return !date.isBefore(DateUtils.dateOnly(_customStartDate!)) &&
               !date.isAfter(DateUtils.dateOnly(_customEndDate!));
    }
  }

  DateTime get _startOfWeek =>
      DateUtils.addDaysToDate(_selectedDate, 1 - _selectedDate.weekday);

  bool _isSameWeek(DateTime date) =>
      !date.isBefore(_startOfWeek) && !date.isAfter(DateUtils.addDaysToDate(_startOfWeek, 6));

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
        final start = _startOfWeek;
        final end = DateUtils.addDaysToDate(start, 6);
        return start.month == end.month
            ? '${start.day}-${end.day} ${_getMonthName(end.month)}'
            : '${start.day} ${_getMonthName(start.month)} - ${end.day} ${_getMonthName(end.month)}';
      case DateFilterMode.custom:
        if (_customStartDate != null && _customEndDate != null) {
          return '${_customStartDate!.day}/${_customStartDate!.month} - ${_customEndDate!.day}/${_customEndDate!.month}';
        }
        return 'Pilih Tanggal';
    }
  }

  /// Label saldo di tengah grafik: saldonya hanya untuk periode yang sedang disaring.
  String get balanceLabel {
    if (_dateFilterMode == DateFilterMode.custom && _customStartDate != null && _customEndDate != null) {
      final today = DateTime.now();
      if (DateUtils.isSameDay(_customStartDate, today) && DateUtils.isSameDay(_customEndDate, today)) {
        return 'Saldo hari ini';
      }
    }
    return 'Saldo $dateFilterLabel';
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

  /// Panah kiri/kanan: geser sebulan, seminggu, atau sepanjang rentang pilihan.
  void changePeriod(int offset) {
    if (_dateFilterMode == DateFilterMode.weekly) {
      _selectedDate = DateUtils.addDaysToDate(_selectedDate, 7 * offset);
    } else if (_dateFilterMode == DateFilterMode.custom && _customStartDate != null && _customEndDate != null) {
      final start = DateUtils.dateOnly(_customStartDate!), end = DateUtils.dateOnly(_customEndDate!);
      final days = (DateTime.utc(end.year, end.month, end.day)
              .difference(DateTime.utc(start.year, start.month, start.day))
              .inDays + 1) * offset;
      _customStartDate = DateUtils.addDaysToDate(start, days);
      _customEndDate = DateUtils.addDaysToDate(end, days);
    } else {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + offset);
    }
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

    _loadSettings();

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

  void _loadSettings() {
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
  }

  /// Box pengaturan, untuk tanda popup donasi dan kabar versi.
  Box get settingsBox => _settingsBox;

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
    final isInUse = transactions.any((tx) => tx.categoryId == id) ||
        recurringTransactions.any((r) => r.categoryId == id);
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
    final isInUse = transactions.any((tx) => tx.accountId == id) ||
        recurringTransactions.any((r) => r.accountId == id);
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

  /// Batas transaksi otomatis untuk sekali buka; sisanya dibuat pada pembukaan berikutnya.
  static const int maxGenerated = 1000;

  /// Process all due recurring transactions and generate actual transactions
  Future<int> processRecurringTransactions({DateTime? now}) async {
    int generatedCount = 0;

    for (var recurring in recurringTransactions) {
      // Generate transactions for all missed occurrences
      while (generatedCount < maxGenerated && recurring.isDue(now)) {
        final nextDate = recurring.getNextOccurrence();
        // Satu id per kejadian, jadi kejadian yang sama tidak mungkin tercatat dua kali.
        final id = 'tx_${recurring.id}_${nextDate.year * 10000 + nextDate.month * 100 + nextDate.day}';

        if (!_transactionsBox.containsKey(id)) {
          await _transactionsBox.put(
            id,
            TransactionItem(
              id: id,
              amount: recurring.amount,
              date: nextDate,
              categoryId: recurring.categoryId,
              accountId: recurring.accountId,
              note: '[Auto] ${recurring.name}${recurring.note != null ? " - ${recurring.note}" : ""}',
            ),
          );
          generatedCount++;
        }

        // Update lastGenerated
        recurring.lastGenerated = nextDate;
        await recurring.save();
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
      final amountStr = CurrencyFormatter.plain(tx.amount);

      csv += '${[dateStr, acc.name, cat.name, typeStr, amountStr, tx.note ?? '-'].map(_csvCell).join(';')}\n';
    }
    return csv;
  }

  String _csvCell(String value) =>
      value.contains(RegExp('[;"\r\n]')) ? '"${value.replaceAll('"', '""')}"' : value;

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
    double angka(double v) => v.isFinite ? v : 0;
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
        'iconCodePoint': cat.iconCodePoint,
        'colorValue': cat.colorValue,
        'type': cat.type == TransactionType.expense ? 'expense' : 'income',
        'budget': angka(cat.budget),
      }).toList(),
      'accounts': accounts.map((acc) => {
        'id': acc.id,
        'name': acc.name,
        'iconCodePoint': acc.iconCodePoint,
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
        'goalTarget': angka(_goalTargetAmount),
        'goalSaved': angka(_goalSavedAmount),
      },
    };

    return const JsonEncoder.withIndent('  ').convert(backupData);
  }

  /// Ganti seluruh data dengan isi cadangan yang sudah lolos [bacaCadangan].
  /// Kalau penulisan gagal, data lama dikembalikan dan hasilnya false.
  Future<bool> pulihkan(IsiCadangan isi) async {
    final boxes = <Box>[_categoriesBox, _accountsBox, _transactionsBox, _recurringBox];
    final baru = <Map<dynamic, dynamic>>[isi.categories, isi.accounts, isi.transactions, isi.recurring];
    final lama = [for (final box in boxes) box.toMap()];
    final pengaturanLama = {for (final k in isi.settings.keys) k: _settingsBox.get(k)};

    // Semua ditulis dulu baru sisanya dihapus: aplikasi yang terhenti di tengah tidak kehilangan data.
    Future<void> tulis(List<Map<dynamic, dynamic>> isiBox, Map<String, dynamic> pengaturan) async {
      for (var i = 0; i < boxes.length; i++) {
        await boxes[i].putAll(isiBox[i]);
      }
      for (var i = 0; i < boxes.length; i++) {
        await boxes[i].deleteAll(boxes[i].keys.where((k) => !isiBox[i].containsKey(k)).toList());
        await boxes[i].flush();
      }
      for (final e in pengaturan.entries) {
        e.value == null ? await _settingsBox.delete(e.key) : await _settingsBox.put(e.key, e.value);
      }
    }

    var berhasil = true;
    try {
      await tulis(baru, isi.settings);
    } catch (e) {
      berhasil = false;
      try {
        await tulis(lama, pengaturanLama);
      } catch (_) {
        // Penyimpanan rusak total; tidak ada yang bisa dilakukan di sini.
      }
    }

    _loadSettings();
    if (!_accountsBox.containsKey(_selectedAccountId)) _selectedAccountId = 'all';
    notifyListeners();
    return berhasil;
  }

  Future<bool> importBackupData(String jsonString) async {
    try {
      return await pulihkan(bacaCadangan(jsonString));
    } on CadanganDitolak {
      return false;
    }
  }
}
