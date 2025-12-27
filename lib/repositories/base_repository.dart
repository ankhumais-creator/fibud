import 'package:hive/hive.dart';

/// Base repository interface for data operations
abstract class BaseRepository<T> {
  Box<T> get box;
  
  /// Get all items from storage
  List<T> getAll() => box.values.toList();
  
  /// Get item by ID
  T? getById(String id) => box.get(id);
  
  /// Add new item
  Future<void> add(String id, T item) async {
    await box.put(id, item);
  }
  
  /// Update existing item
  Future<void> update(String id, T item) async {
    await box.put(id, item);
  }
  
  /// Delete item by ID
  Future<void> delete(String id) async {
    await box.delete(id);
  }
  
  /// Check if item exists
  bool exists(String id) => box.containsKey(id);
  
  /// Get count of items
  int get count => box.length;
  
  /// Check if empty
  bool get isEmpty => box.isEmpty;
  
  /// Clear all items
  Future<void> clear() async {
    await box.clear();
  }
}
