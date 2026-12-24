import 'package:fibud/core/utils/currency_formatter.dart';
import 'dart:io';

import 'package:fibud/providers/wallet_provider.dart';
import 'package:fibud/screens/home_screen.dart';
import 'package:fibud/widgets/dialogs/add_transaction_modal.dart';
import 'package:fibud/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helper_hive.dart';

void main() {
  const judul = 'Aplikasi ini gratis';
  late Directory folder;
  late WalletProvider p;

  Future<void> siapkan(WidgetTester tester) async {
    await tester.runAsync(() async {
      await initializeDateFormatting('id_ID', null);
      folder = await siapkanHive();
      p = await buatProvider();
      // Kabar versi dianggap sudah dicek hari ini, supaya tes tidak memakai internet.
      await p.settingsBox.put('kabar_versi_cek', DateTime.now().toIso8601String().substring(0, 10));
    });
    addTearDown(() => tester.runAsync(() => bereskanHive(folder)));
    tester.view.physicalSize = const Size(600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> buka(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: HomeScreen(provider: p)));
    await tester.pumpAndSettle();
  }

  testWidgets('popup donasi: Nanti aja muncul lagi, Aku sudah donasi tidak', (tester) async {
    await siapkan(tester);
    await buka(tester);
    expect(find.text(judul), findsOneWidget);
    await tester.tap(find.text('Nanti aja'));
    await tester.pumpAndSettle();
    expect(find.text(judul), findsNothing);
    expect(p.settingsBox.get('sudah_donasi'), isNull);

    await buka(tester);
    expect(find.text(judul), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.text(judul), findsNothing);

    await buka(tester);
    await tester.runAsync(() async {
      await tester.tap(find.text('Aku sudah donasi'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(p.settingsBox.get('sudah_donasi'), '1');

    await buka(tester);
    expect(find.text(judul), findsNothing);
  });

  testWidgets('rupiah: tombol 000, bukan titik', (tester) async {
    await siapkan(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddTransactionModal(type: TransactionType.expense, provider: p, onSubmit: () {}),
        ),
      ),
    );
    expect(find.byIcon(Icons.circle), findsNothing);
    await tester.tap(find.text('000'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('000'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 5000'), findsOneWidget);
  });

  testWidgets('tombol simpan menjelaskan yang kurang; titik tidak membuat galat', (tester) async {
    await siapkan(tester);
    CurrencyFormatter.setCurrency('USD', r'$');
    addTearDown(() => CurrencyFormatter.setCurrency('IDR', 'Rp'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddTransactionModal(type: TransactionType.expense, provider: p, onSubmit: () {}),
        ),
      ),
    );
    expect(find.text('Pilih kategori dulu'), findsOneWidget);
    await tester.tap(find.text('Makan'));
    await tester.pumpAndSettle();
    expect(find.text('Isi nominal dulu'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.circle));
    await tester.tap(find.byIcon(Icons.circle));
    await tester.pumpAndSettle();
    expect(find.text(r'$ 0.'), findsOneWidget);
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text(r'$ 0.5'), findsOneWidget);
    expect(find.text('SIMPAN TRANSAKSI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
