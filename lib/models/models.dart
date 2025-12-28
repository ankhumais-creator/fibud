import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'models.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  expense,
  @HiveField(1)
  income
}

@HiveType(typeId: 1)
class Account extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final int iconCodePoint;

  Account({
    required this.id, 
    required this.name, 
    required this.iconCodePoint,
  });

  // Factory constructor untuk kemudahan
  factory Account.create({
    required String id,
    required String name,
    required IconData icon,
  }) {
    return Account(
      id: id,
      name: name,
      iconCodePoint: icon.codePoint,
    );
  }

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Account copyWith({String? name, IconData? icon}) {
    return Account(
      id: id,
      name: name ?? this.name,
      iconCodePoint: icon?.codePoint ?? iconCodePoint,
    );
  }
}

@HiveType(typeId: 2)
class Category extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final int iconCodePoint;
  
  @HiveField(3)
  final int colorValue;
  
  @HiveField(4)
  final TransactionType type;
  
  @HiveField(5)
  final double budget;

  Category({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.type,
    this.budget = 0,
  });

  // Factory constructor untuk kemudahan
  factory Category.create({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
    required TransactionType type,
    double budget = 0,
  }) {
    return Category(
      id: id,
      name: name,
      iconCodePoint: icon.codePoint,
      colorValue: color.toARGB32(),
      type: type,
      budget: budget,
    );
  }

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get color => Color(colorValue);

  Category copyWith({String? name, IconData? icon, Color? color, double? budget}) {
    return Category(
      id: id,
      name: name ?? this.name,
      iconCodePoint: icon?.codePoint ?? iconCodePoint,
      colorValue: color?.toARGB32() ?? colorValue,
      type: type,
      budget: budget ?? this.budget,
    );
  }
}

@HiveType(typeId: 3)
class TransactionItem extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final double amount;
  
  @HiveField(2)
  final DateTime date;
  
  @HiveField(3)
  final String categoryId;
  
  @HiveField(4)
  final String? note;
  
  @HiveField(5)
  final String accountId;

  TransactionItem({
    required this.id,
    required this.amount,
    required this.date,
    required this.categoryId,
    this.note,
    this.accountId = 'acc1',
  });
}

@HiveType(typeId: 4)
enum RecurringFrequency {
  @HiveField(0)
  daily,
  @HiveField(1)
  weekly,
  @HiveField(2)
  monthly,
  @HiveField(3)
  yearly
}

@HiveType(typeId: 5)
class RecurringTransaction extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final double amount;
  
  @HiveField(3)
  final String categoryId;
  
  @HiveField(4)
  final String accountId;
  
  @HiveField(5)
  final String? note;
  
  @HiveField(6)
  final RecurringFrequency frequency;
  
  @HiveField(7)
  final DateTime startDate;
  
  @HiveField(8)
  final DateTime? endDate;
  
  @HiveField(9)
  DateTime lastGenerated;
  
  @HiveField(10)
  bool isActive;

  RecurringTransaction({
    required this.id,
    required this.name,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    this.note,
    required this.frequency,
    required this.startDate,
    this.endDate,
    required this.lastGenerated,
    this.isActive = true,
  });

  RecurringTransaction copyWith({
    String? name,
    double? amount,
    String? categoryId,
    String? accountId,
    String? note,
    RecurringFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? lastGenerated,
    bool? isActive,
  }) {
    return RecurringTransaction(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      note: note ?? this.note,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      lastGenerated: lastGenerated ?? this.lastGenerated,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Calculate the next occurrence date based on frequency
  DateTime getNextOccurrence() {
    DateTime next = lastGenerated;
    switch (frequency) {
      case RecurringFrequency.daily:
        next = next.add(const Duration(days: 1));
        break;
      case RecurringFrequency.weekly:
        next = next.add(const Duration(days: 7));
        break;
      case RecurringFrequency.monthly:
        next = DateTime(next.year, next.month + 1, next.day);
        break;
      case RecurringFrequency.yearly:
        next = DateTime(next.year + 1, next.month, next.day);
        break;
    }
    return next;
  }

  /// Check if this recurring transaction is due
  bool isDue() {
    if (!isActive) return false;
    if (endDate != null && DateTime.now().isAfter(endDate!)) return false;
    
    final nextOccurrence = getNextOccurrence();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDate = DateTime(nextOccurrence.year, nextOccurrence.month, nextOccurrence.day);
    
    return !nextDate.isAfter(today);
  }

  /// Get frequency label in Indonesian
  String get frequencyLabel {
    switch (frequency) {
      case RecurringFrequency.daily:
        return 'Harian';
      case RecurringFrequency.weekly:
        return 'Mingguan';
      case RecurringFrequency.monthly:
        return 'Bulanan';
      case RecurringFrequency.yearly:
        return 'Tahunan';
    }
  }
}

// Data Dummy Kategori - menggunakan factory constructor
List<Category> get defaultCategories => [
  Category.create(id: 'c1', name: 'Makan', icon: Icons.restaurant, color: Colors.redAccent, type: TransactionType.expense),
  Category.create(id: 'c2', name: 'Transport', icon: Icons.directions_car, color: Colors.blueAccent, type: TransactionType.expense),
  Category.create(id: 'c3', name: 'Belanja', icon: Icons.shopping_cart, color: Colors.orange, type: TransactionType.expense),
  Category.create(id: 'c4', name: 'Rumah', icon: Icons.home, color: Colors.purple, type: TransactionType.expense),
  Category.create(id: 'c5', name: 'Gaji', icon: Icons.attach_money, color: Colors.green, type: TransactionType.income),
  Category.create(id: 'c6', name: 'Hiburan', icon: Icons.movie, color: Colors.pink, type: TransactionType.expense),
];

// Data Default Akun - menggunakan factory constructor
List<Account> get defaultAccounts => [
  Account.create(id: 'acc1', name: 'Dompet Utama', icon: Icons.wallet),
];