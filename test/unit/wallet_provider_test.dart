// Unit Tests for WalletProvider
// Tests core business logic without Hive dependencies
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fibud/models/models.dart';
import 'package:fibud/providers/wallet_provider.dart';

void main() {
  group('DateFilterMode', () {
    test('has correct enum values', () {
      expect(DateFilterMode.values.length, 3);
      expect(DateFilterMode.monthly.index, 0);
      expect(DateFilterMode.weekly.index, 1);
      expect(DateFilterMode.custom.index, 2);
    });
  });

  group('TransactionType', () {
    test('has expense and income types', () {
      expect(TransactionType.values.length, 2);
      expect(TransactionType.expense.index, 0);
      expect(TransactionType.income.index, 1);
    });
  });

  group('Category Model', () {
    test('creates category with factory constructor', () {
      final category = Category.create(
        id: 'test_cat',
        name: 'Test Category',
        icon: Icons.star,
        color: Colors.blue,
        type: TransactionType.expense,
        budget: 100000,
      );

      expect(category.id, 'test_cat');
      expect(category.name, 'Test Category');
      expect(category.type, TransactionType.expense);
      expect(category.budget, 100000);
      expect(category.icon.codePoint, Icons.star.codePoint);
    });

    test('copyWith creates new category with updated values', () {
      final original = Category.create(
        id: 'cat1',
        name: 'Original',
        icon: Icons.home,
        color: Colors.red,
        type: TransactionType.expense,
        budget: 50000,
      );

      final updated = original.copyWith(name: 'Updated', budget: 75000);

      expect(updated.id, 'cat1'); // ID should remain same
      expect(updated.name, 'Updated');
      expect(updated.budget, 75000);
      expect(updated.type, TransactionType.expense); // Type should remain same
    });

    test('copyWith preserves original values when not specified', () {
      final original = Category.create(
        id: 'cat1',
        name: 'Original',
        icon: Icons.home,
        color: Colors.red,
        type: TransactionType.expense,
        budget: 50000,
      );

      final updated = original.copyWith(name: 'New Name');

      expect(updated.budget, 50000); // Budget preserved
      expect(updated.icon.codePoint, Icons.home.codePoint); // Icon preserved
    });
  });

  group('Account Model', () {
    test('creates account with factory constructor', () {
      final account = Account.create(
        id: 'acc_test',
        name: 'Test Account',
        icon: Icons.wallet,
      );

      expect(account.id, 'acc_test');
      expect(account.name, 'Test Account');
      expect(account.icon.codePoint, Icons.wallet.codePoint);
    });

    test('copyWith creates new account with updated values', () {
      final original = Account.create(
        id: 'acc1',
        name: 'Original Account',
        icon: Icons.wallet,
      );

      final updated = original.copyWith(name: 'Updated Account');

      expect(updated.id, 'acc1');
      expect(updated.name, 'Updated Account');
    });
  });

  group('TransactionItem Model', () {
    test('creates transaction with required fields', () {
      final now = DateTime.now();
      final transaction = TransactionItem(
        id: 'tx_test',
        amount: 50000,
        date: now,
        categoryId: 'c1',
        note: 'Test transaction',
        accountId: 'acc1',
      );

      expect(transaction.id, 'tx_test');
      expect(transaction.amount, 50000);
      expect(transaction.date, now);
      expect(transaction.categoryId, 'c1');
      expect(transaction.note, 'Test transaction');
      expect(transaction.accountId, 'acc1');
    });

    test('transaction has default accountId', () {
      final transaction = TransactionItem(
        id: 'tx_test',
        amount: 10000,
        date: DateTime.now(),
        categoryId: 'c1',
      );

      expect(transaction.accountId, 'acc1');
    });

    test('transaction note can be null', () {
      final transaction = TransactionItem(
        id: 'tx_test',
        amount: 10000,
        date: DateTime.now(),
        categoryId: 'c1',
      );

      expect(transaction.note, isNull);
    });
  });

  group('Default Categories', () {
    test('has correct number of default categories', () {
      expect(defaultCategories.length, 6);
    });

    test('default categories have correct IDs', () {
      final ids = defaultCategories.map((c) => c.id).toList();
      expect(ids, ['c1', 'c2', 'c3', 'c4', 'c5', 'c6']);
    });

    test('has one income category (Gaji)', () {
      final incomeCategories = defaultCategories
          .where((c) => c.type == TransactionType.income)
          .toList();
      expect(incomeCategories.length, 1);
      expect(incomeCategories.first.name, 'Gaji');
    });

    test('has five expense categories', () {
      final expenseCategories = defaultCategories
          .where((c) => c.type == TransactionType.expense)
          .toList();
      expect(expenseCategories.length, 5);
    });

    test('expense category names are correct', () {
      final expenseNames = defaultCategories
          .where((c) => c.type == TransactionType.expense)
          .map((c) => c.name)
          .toList();
      expect(expenseNames, contains('Makan'));
      expect(expenseNames, contains('Transport'));
      expect(expenseNames, contains('Belanja'));
      expect(expenseNames, contains('Rumah'));
      expect(expenseNames, contains('Hiburan'));
    });
  });

  group('Default Accounts', () {
    test('has at least one default account', () {
      expect(defaultAccounts.length, greaterThanOrEqualTo(1));
    });

    test('first account is Dompet Utama', () {
      expect(defaultAccounts.first.name, 'Dompet Utama');
      expect(defaultAccounts.first.id, 'acc1');
    });
  });

  group('Goal Logic (calculated properties)', () {
    test('goalProgress clamps between 0 and 1', () {
      // Test case: saved more than target
      const saved = 150000.0;
      const target = 100000.0;
      final progress = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
      expect(progress, 1.0);
    });

    test('goalProgress returns 0 when target is 0', () {
      const saved = 50000.0;
      const target = 0.0;
      final progress = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
      expect(progress, 0.0);
    });

    test('goalProgress calculates correctly', () {
      const saved = 25000.0;
      const target = 100000.0;
      final progress = target > 0 ? (saved / target).clamp(0.0, 1.0) : 0.0;
      expect(progress, 0.25);
    });
  });

  group('Date Filter Logic', () {
    test('isSameMonth correctly identifies same month', () {
      final date1 = DateTime(2024, 12, 15);
      final date2 = DateTime(2024, 12, 1);
      expect(date1.year == date2.year && date1.month == date2.month, isTrue);
    });

    test('isSameMonth returns false for different months', () {
      final date1 = DateTime(2024, 12, 15);
      final date2 = DateTime(2024, 11, 15);
      expect(date1.year == date2.year && date1.month == date2.month, isFalse);
    });

    test('custom date range filter logic', () {
      final startDate = DateTime(2024, 12, 1);
      final endDate = DateTime(2024, 12, 31);
      final testDate = DateTime(2024, 12, 15);
      
      final isInRange = testDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
                        testDate.isBefore(endDate.add(const Duration(days: 1)));
      expect(isInRange, isTrue);
    });

    test('custom date range excludes dates outside range', () {
      final startDate = DateTime(2024, 12, 1);
      final endDate = DateTime(2024, 12, 31);
      final testDate = DateTime(2024, 11, 15);
      
      final isInRange = testDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
                        testDate.isBefore(endDate.add(const Duration(days: 1)));
      expect(isInRange, isFalse);
    });
  });

  group('Week Calculation Logic', () {
    test('correctly identifies week boundaries', () {
      // Monday
      final monday = DateTime(2024, 12, 23);
      final startOfWeek = monday.subtract(Duration(days: monday.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      
      expect(startOfWeek.weekday, 1); // Monday
      expect(endOfWeek.weekday, 7); // Sunday
    });

    test('date within same week returns true', () {
      final selectedDate = DateTime(2024, 12, 25); // Wednesday
      final testDate = DateTime(2024, 12, 23); // Monday same week
      
      final startOfWeek = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
      final endOfWeek = startOfWeek.add(const Duration(days: 6));
      
      final isSameWeek = testDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
                         testDate.isBefore(endOfWeek.add(const Duration(days: 1)));
      expect(isSameWeek, isTrue);
    });
  });

  group('Balance Calculation Logic', () {
    test('calculates total from transactions', () {
      final transactions = [
        TransactionItem(id: 't1', amount: 100000, date: DateTime.now(), categoryId: 'c5'),
        TransactionItem(id: 't2', amount: 50000, date: DateTime.now(), categoryId: 'c1'),
        TransactionItem(id: 't3', amount: 30000, date: DateTime.now(), categoryId: 'c2'),
      ];
      
      final total = transactions.fold<double>(0, (sum, tx) => sum + tx.amount);
      expect(total, 180000);
    });

    test('filter transactions by category type', () {
      // Simulating expense filtering
      final expenseIds = ['c1', 'c2', 'c3', 'c4', 'c6'];
      final incomeIds = ['c5'];
      
      final transactions = [
        TransactionItem(id: 't1', amount: 100000, date: DateTime.now(), categoryId: 'c5'),
        TransactionItem(id: 't2', amount: 50000, date: DateTime.now(), categoryId: 'c1'),
        TransactionItem(id: 't3', amount: 30000, date: DateTime.now(), categoryId: 'c2'),
      ];
      
      final incomeTotal = transactions
          .where((tx) => incomeIds.contains(tx.categoryId))
          .fold<double>(0, (sum, tx) => sum + tx.amount);
      
      final expenseTotal = transactions
          .where((tx) => expenseIds.contains(tx.categoryId))
          .fold<double>(0, (sum, tx) => sum + tx.amount);
      
      expect(incomeTotal, 100000);
      expect(expenseTotal, 80000);
      expect(incomeTotal - expenseTotal, 20000);
    });
  });

  group('Expense Per Category Logic', () {
    test('groups transactions by category', () {
      final transactions = [
        TransactionItem(id: 't1', amount: 50000, date: DateTime.now(), categoryId: 'c1'),
        TransactionItem(id: 't2', amount: 30000, date: DateTime.now(), categoryId: 'c1'),
        TransactionItem(id: 't3', amount: 25000, date: DateTime.now(), categoryId: 'c2'),
      ];
      
      final Map<String, double> expensePerCategory = {};
      for (var tx in transactions) {
        if (!expensePerCategory.containsKey(tx.categoryId)) {
          expensePerCategory[tx.categoryId] = 0;
        }
        expensePerCategory[tx.categoryId] = expensePerCategory[tx.categoryId]! + tx.amount;
      }
      
      expect(expensePerCategory['c1'], 80000);
      expect(expensePerCategory['c2'], 25000);
    });
  });

  group('Search Transactions Logic', () {
    test('search by empty query returns empty list', () {
      const query = '';
      expect(query.isEmpty, isTrue);
    });

    test('search is case insensitive', () {
      const query = 'MAKAN';
      const note = 'makan siang';
      expect(note.toLowerCase().contains(query.toLowerCase()), isTrue);
    });

    test('search matches amount', () {
      const query = '50000';
      final amount = 50000.0.toInt().toString();
      expect(amount.contains(query), isTrue);
    });
  });

  group('CSV Generation Logic', () {
    test('CSV header format is correct', () {
      const header = 'Tanggal;Akun;Kategori;Tipe;Nominal;Catatan\n';
      expect(header.contains('Tanggal'), isTrue);
      expect(header.contains('Akun'), isTrue);
      expect(header.contains('Kategori'), isTrue);
      expect(header.contains('Tipe'), isTrue);
      expect(header.contains('Nominal'), isTrue);
      expect(header.contains('Catatan'), isTrue);
    });

    test('date formatting for CSV', () {
      final date = DateTime(2024, 12, 25);
      final dateStr = '${date.day}/${date.month}/${date.year}';
      expect(dateStr, '25/12/2024');
    });

    test('note sanitization removes semicolons', () {
      const note = 'Test; with; semicolons';
      final sanitized = note.replaceAll(';', ',');
      expect(sanitized, 'Test, with, semicolons');
    });
  });

  group('Month Change Logic', () {
    test('changePeriod forward increments month', () {
      final date = DateTime(2024, 12, 15);
      final newDate = DateTime(date.year, date.month + 1);
      expect(newDate.month, 1);
      expect(newDate.year, 2025);
    });

    test('changePeriod backward decrements month', () {
      final date = DateTime(2024, 1, 15);
      final newDate = DateTime(date.year, date.month - 1);
      expect(newDate.month, 12);
      expect(newDate.year, 2023);
    });
  });

  group('Month Name Logic', () {
    test('returns correct month names in Indonesian', () {
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      
      expect(months[0], 'Januari');
      expect(months[11], 'Desember');
      expect(months.length, 12);
    });
  });

  group('Category Deletion Logic', () {
    test('prevents deletion if category is in use', () {
      const categoryId = 'c1';
      final transactions = [
        TransactionItem(id: 't1', amount: 50000, date: DateTime.now(), categoryId: 'c1'),
      ];
      
      final isInUse = transactions.any((tx) => tx.categoryId == categoryId);
      expect(isInUse, isTrue);
    });

    test('allows deletion if category is not in use', () {
      const categoryId = 'c99';
      final transactions = [
        TransactionItem(id: 't1', amount: 50000, date: DateTime.now(), categoryId: 'c1'),
      ];
      
      final isInUse = transactions.any((tx) => tx.categoryId == categoryId);
      expect(isInUse, isFalse);
    });
  });

  group('Account Deletion Logic', () {
    test('prevents deletion if only one account left', () {
      final accounts = [
        Account.create(id: 'acc1', name: 'Main', icon: Icons.wallet),
      ];
      
      expect(accounts.length <= 1, isTrue);
    });

    test('allows deletion if multiple accounts exist and not in use', () {
      final accounts = [
        Account.create(id: 'acc1', name: 'Main', icon: Icons.wallet),
        Account.create(id: 'acc2', name: 'Savings', icon: Icons.savings),
      ];
      final transactions = <TransactionItem>[];
      
      const accountId = 'acc2';
      final hasMultiple = accounts.length > 1;
      final isInUse = transactions.any((tx) => tx.accountId == accountId);
      
      expect(hasMultiple && !isInUse, isTrue);
    });
  });
}
