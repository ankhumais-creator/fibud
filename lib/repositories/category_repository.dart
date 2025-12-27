import 'package:hive/hive.dart';
import '../models/models.dart';
import 'base_repository.dart';

/// Repository for managing Category data
class CategoryRepository extends BaseRepository<Category> {
  late Box<Category> _box;
  
  @override
  Box<Category> get box => _box;
  
  /// Initialize the repository
  Future<void> init() async {
    _box = await Hive.openBox<Category>('categories');
  }
  
  /// Get categories by type
  List<Category> getByType(TransactionType type) {
    return getAll().where((c) => c.type == type).toList();
  }
  
  /// Get expense categories
  List<Category> get expenseCategories => getByType(TransactionType.expense);
  
  /// Get income categories
  List<Category> get incomeCategories => getByType(TransactionType.income);
  
  /// Initialize default categories if empty
  Future<void> initDefaults() async {
    if (isEmpty) {
      for (var cat in defaultCategories) {
        await add(cat.id, cat);
      }
    }
  }
  
  /// Update category budget
  Future<void> updateBudget(String id, double budget) async {
    final cat = getById(id);
    if (cat != null) {
      final updated = cat.copyWith(budget: budget);
      await update(id, updated);
    }
  }
}
