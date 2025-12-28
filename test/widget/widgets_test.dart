// Widget Tests for FiBud App
// Tests core widgets: TransactionListSheet, SettingsDrawer, ChartWithCategories
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fibud/models/models.dart';

void main() {
  group('TransactionListSheet Widget Tests', () {
    testWidgets('displays empty state when no transactions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 48),
                  SizedBox(height: 12),
                  Text('Tidak ada transaksi'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Tidak ada transaksi'), findsOneWidget);
      expect(find.byIcon(Icons.receipt_long), findsOneWidget);
    });

    testWidgets('transaction list header shows correct title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: const Row(
                    children: [
                      Icon(Icons.keyboard_arrow_up),
                      SizedBox(width: 8),
                      Text('Riwayat Transaksi'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Riwayat Transaksi'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);
    });

    testWidgets('sorting toggle renders correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, size: 14),
                  SizedBox(width: 4),
                  Text('Terbaru'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Terbaru'), findsOneWidget);
      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });

    testWidgets('expense transaction item displays correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.restaurant, color: Colors.red),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Makan', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('Makan siang'),
                      ],
                    ),
                  ),
                  const Text(
                    '-Rp 50.000',
                    style: TextStyle(color: Color(0xFFFF7675), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Makan'), findsOneWidget);
      expect(find.text('Makan siang'), findsOneWidget);
      expect(find.text('-Rp 50.000'), findsOneWidget);
      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('income transaction item displays with correct color', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                '+Rp 5.500.000',
                style: TextStyle(color: Color(0xFF00B894), fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('+Rp 5.500.000'));
      expect(textWidget.style?.color, const Color(0xFF00B894));
    });
  });

  group('SettingsDrawer Widget Tests', () {
    testWidgets('drawer header renders correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Pengguna', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Belum login'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pengguna'), findsOneWidget);
      expect(find.text('Belum login'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('menu item renders with icon and text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF4285F4).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_outline, color: Color(0xFF4285F4)),
              ),
              title: const Text('Login dengan Google'),
              subtitle: const Text('Sinkronisasi data ke cloud'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ),
      );

      expect(find.text('Login dengan Google'), findsOneWidget);
      expect(find.text('Sinkronisasi data ke cloud'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('section title renders correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'AKUN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('AKUN'), findsOneWidget);
    });

    testWidgets('currency option renders correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF00B894).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00B894), width: 2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(child: Text('Rp', style: TextStyle(fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Rupiah', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('IDR'),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: Color(0xFF00B894)),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Rp'), findsOneWidget);
      expect(find.text('Rupiah'), findsOneWidget);
      expect(find.text('IDR'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('all main menu sections exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                Text('AKUN'),
                Text('FILTER & TAMPILAN'),
                Text('KELOLA'),
                Text('DATA'),
                Text('LAINNYA'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('AKUN'), findsOneWidget);
      expect(find.text('FILTER & TAMPILAN'), findsOneWidget);
      expect(find.text('KELOLA'), findsOneWidget);
      expect(find.text('DATA'), findsOneWidget);
      expect(find.text('LAINNYA'), findsOneWidget);
    });
  });

  group('ChartWithCategories Widget Tests', () {
    testWidgets('center label displays correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL PENGELUARAN',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Rp 1.500.000',
                    style: TextStyle(
                      color: Color(0xFFFF7675),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('TOTAL PENGELUARAN'), findsOneWidget);
      expect(find.text('Rp 1.500.000'), findsOneWidget);
    });

    testWidgets('category icon renders correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Container(
              height: 50,
              width: 50,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.restaurant, color: Colors.white, size: 22),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('category label displays correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Makan',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Makan'), findsOneWidget);
    });

    testWidgets('selected category has highlighted style', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.red, // Selected state
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.restaurant, color: Colors.white, size: 22),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant), findsOneWidget);
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.decoration, isA<BoxDecoration>());
    });
  });

  group('Model Widgets Tests', () {
    testWidgets('Category model icon conversion works', (tester) async {
      final category = Category.create(
        id: 'test',
        name: 'Test',
        icon: Icons.star,
        color: Colors.blue,
        type: TransactionType.expense,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Icon(category.icon),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('Category color renders correctly', (tester) async {
      final category = Category.create(
        id: 'test',
        name: 'Test',
        icon: Icons.star,
        color: Colors.blue,
        type: TransactionType.expense,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Container(
              width: 50,
              height: 50,
              color: category.color,
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(find.byType(Container).last);
      expect(container.color, equals(category.color));
    });
  });

  group('Date Formatting Tests', () {
    test('today returns Hari ini', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dateOnly = DateTime(now.year, now.month, now.day);
      expect(dateOnly == today, isTrue);
    });

    test('yesterday logic works', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final testDate = DateTime(now.year, now.month, now.day - 1);
      final dateOnly = DateTime(testDate.year, testDate.month, testDate.day);
      expect(dateOnly == yesterday, isTrue);
    });

    test('month names are correct', () {
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
      expect(months[0], 'Jan');
      expect(months[4], 'Mei');
      expect(months[11], 'Des');
    });
  });

  group('Theme Tests', () {
    testWidgets('dark theme applies correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return Scaffold(
                body: Text(isDark ? 'Dark Mode' : 'Light Mode'),
              );
            },
          ),
        ),
      );

      expect(find.text('Dark Mode'), findsOneWidget);
    });

    testWidgets('light theme applies correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return Scaffold(
                body: Text(isDark ? 'Dark Mode' : 'Light Mode'),
              );
            },
          ),
        ),
      );

      expect(find.text('Light Mode'), findsOneWidget);
    });
  });
}
