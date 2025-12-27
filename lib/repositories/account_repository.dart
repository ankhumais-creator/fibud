import 'package:hive/hive.dart';
import '../models/models.dart';
import 'base_repository.dart';

/// Repository for managing Account data
class AccountRepository extends BaseRepository<Account> {
  late Box<Account> _box;
  
  @override
  Box<Account> get box => _box;
  
  /// Initialize the repository
  Future<void> init() async {
    _box = await Hive.openBox<Account>('accounts');
  }
  
  /// Initialize default accounts if empty
  Future<void> initDefaults() async {
    if (isEmpty) {
      for (var acc in defaultAccounts) {
        await add(acc.id, acc);
      }
    }
  }
  
  /// Get first account (fallback)
  Account? get firstAccount => getAll().isNotEmpty ? getAll().first : null;
  
  /// Check if can delete (must have at least 1 account)
  bool canDelete(String id) => count > 1;
}
