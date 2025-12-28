// Unit Tests for Data Models
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fibud/models/models.dart';

void main() {
  group('TransactionType', () {
    test('has income and expense values', () {
      expect(TransactionType.values.length, 2);
      expect(TransactionType.values, contains(TransactionType.income));
      expect(TransactionType.values, contains(TransactionType.expense));
    });
  });

  group('Category', () {
    test('creates category with all properties', () {
      final category = Category.create(
        id: 'cat1',
        name: 'Food',
        icon: Icons.restaurant,
        color: Colors.red,
        type: TransactionType.expense,
        budget: 500000,
      );

      expect(category.id, 'cat1');
      expect(category.name, 'Food');
      expect(category.icon.codePoint, Icons.restaurant.codePoint);
      expect(category.color.toARGB32(), Colors.red.toARGB32());
      expect(category.type, TransactionType.expense);
      expect(category.budget, 500000);
    });

    test('default budget is 0', () {
      final category = Category.create(
        id: 'cat2',
        name: 'Test',
        icon: Icons.star,
        color: Colors.blue,
        type: TransactionType.expense,
      );

      expect(category.budget, 0);
    });
  });

  group('Account', () {
    test('creates account with required properties', () {
      final account = Account(
        id: 'acc1',
        name: 'Main Wallet',
        iconCodePoint: Icons.account_balance_wallet.codePoint,
      );

      expect(account.id, 'acc1');
      expect(account.name, 'Main Wallet');
      expect(account.icon, isA<IconData>());
    });

    test('Account.create factory works correctly', () {
      final account = Account.create(
        id: 'acc2',
        name: 'Bank',
        icon: Icons.account_balance,
      );

      expect(account.id, 'acc2');
      expect(account.name, 'Bank');
    });

    test('copyWith creates copy with updated values', () {
      final account = Account(
        id: 'acc1',
        name: 'Wallet',
        iconCodePoint: Icons.wallet.codePoint,
      );

      final updated = account.copyWith(name: 'New Name');

      expect(updated.id, 'acc1');
      expect(updated.name, 'New Name');
    });

    test('copyWith preserves original values when not specified', () {
      final account = Account(
        id: 'acc1',
        name: 'Wallet',
        iconCodePoint: Icons.wallet.codePoint,
      );

      final updated = account.copyWith();

      expect(updated.id, account.id);
      expect(updated.name, account.name);
    });
  });

  group('TransactionItem', () {
    test('creates transaction with all properties', () {
      final date = DateTime(2024, 12, 27);
      final tx = TransactionItem(
        id: 'tx1',
        amount: 50000,
        date: date,
        categoryId: 'cat1',
        note: 'Lunch',
        accountId: 'acc1',
      );

      expect(tx.id, 'tx1');
      expect(tx.amount, 50000);
      expect(tx.date, date);
      expect(tx.categoryId, 'cat1');
      expect(tx.note, 'Lunch');
      expect(tx.accountId, 'acc1');
    });

    test('note can be null', () {
      final tx = TransactionItem(
        id: 'tx2',
        amount: 10000,
        date: DateTime.now(),
        categoryId: 'cat1',
        accountId: 'acc1',
      );

      expect(tx.note, isNull);
    });
  });

  group('Default Data', () {
    test('defaultCategories has expense and income categories', () {
      final expenseCategories = defaultCategories
          .where((c) => c.type == TransactionType.expense);
      final incomeCategories = defaultCategories
          .where((c) => c.type == TransactionType.income);

      expect(expenseCategories.isNotEmpty, true);
      expect(incomeCategories.isNotEmpty, true);
    });

    test('defaultAccounts is not empty', () {
      expect(defaultAccounts.isNotEmpty, true);
    });

    test('all defaultCategories have unique ids', () {
      final ids = defaultCategories.map((c) => c.id).toSet();
      expect(ids.length, defaultCategories.length);
    });
  });
}
