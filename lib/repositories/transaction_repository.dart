import 'package:hive/hive.dart';
import '../models/models.dart';
import 'base_repository.dart';

/// Repository for managing TransactionItem data
class TransactionRepository extends BaseRepository<TransactionItem> {
  late Box<TransactionItem> _box;
  
  @override
  Box<TransactionItem> get box => _box;
  
  /// Initialize the repository
  Future<void> init() async {
    _box = await Hive.openBox<TransactionItem>('transactions');
  }
  
  /// Get transactions filtered by date range
  List<TransactionItem> getByDateRange(DateTime start, DateTime end) {
    return getAll().where((tx) {
      return tx.date.isAfter(start.subtract(const Duration(days: 1))) &&
             tx.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }
  
  /// Get transactions for a specific month
  List<TransactionItem> getByMonth(int year, int month) {
    return getAll().where((tx) {
      return tx.date.year == year && tx.date.month == month;
    }).toList();
  }
  
  /// Get transactions by category ID
  List<TransactionItem> getByCategoryId(String categoryId) {
    return getAll().where((tx) => tx.categoryId == categoryId).toList();
  }
  
  /// Get transactions by account ID
  List<TransactionItem> getByAccountId(String accountId) {
    return getAll().where((tx) => tx.accountId == accountId).toList();
  }
  
  /// Search transactions by query
  List<TransactionItem> search(String query, List<Category> categories, List<Account> accounts) {
    if (query.isEmpty) return [];
    final lowerQuery = query.toLowerCase();
    
    return getAll().where((tx) {
      final cat = categories.where((c) => c.id == tx.categoryId).firstOrNull;
      final acc = accounts.where((a) => a.id == tx.accountId).firstOrNull;
      final catName = cat?.name.toLowerCase() ?? '';
      final accName = acc?.name.toLowerCase() ?? '';
      final note = tx.note?.toLowerCase() ?? '';
      final amount = tx.amount.toInt().toString();
      
      return catName.contains(lowerQuery) || 
             note.contains(lowerQuery) || 
             accName.contains(lowerQuery) || 
             amount.contains(lowerQuery);
    }).toList();
  }
}
