import 'dart:convert';
import 'dart:io';

import 'package:fibud/models/models.dart';
import 'package:fibud/providers/wallet_provider.dart';
import 'package:fibud/services/cadangan.dart';
import 'package:fibud/services/excel_service.dart';
import 'package:fibud/services/kabar_versi.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helper_hive.dart';

const catatanSulit = 'C:\\data\\baru "kutip"\nbaris {dua} [tiga], ; 🎉 ☕';

TransactionItem tx(String id, double amount, DateTime date, {String cat = 'c1', String? note}) =>
    TransactionItem(id: id, amount: amount, date: date, categoryId: cat, note: note);

RecurringTransaction berulang(
  RecurringFrequency f,
  DateTime mulai, {
  DateTime? akhir,
  String id = 'rec_1',
}) =>
    RecurringTransaction(
      id: id,
      name: 'Langganan',
      amount: 50000,
      categoryId: 'c1',
      accountId: 'acc1',
      frequency: f,
      startDate: mulai,
      endDate: akhir,
      lastGenerated: mulai.subtract(const Duration(days: 1)),
    );

void main() {
  late Directory folder;
  late WalletProvider p;

  setUp(() async {
    folder = await siapkanHive();
    p = await buatProvider();
  });
  tearDown(() => bereskanHive(folder));

  List<String> tanggal() {
    final semua = p.transactions.map((t) => t.date).toList()..sort();
    return semua.map((d) => '${d.year}-${d.month}-${d.day}').toList();
  }

  group('transaksi berulang', () {
    test('bulanan tanggal 31 jatuh di akhir bulan pendek lalu kembali', () async {
      await p.addRecurring(berulang(RecurringFrequency.monthly, DateTime(2027, 1, 31)));
      await p.processRecurringTransactions(now: DateTime(2027, 5, 1));
      expect(tanggal(), ['2027-1-31', '2027-2-28', '2027-3-31', '2027-4-30']);
    });

    test('tahun kabisat: bulanan 30 dan tahunan 29 Februari', () async {
      await p.addRecurring(berulang(RecurringFrequency.monthly, DateTime(2028, 1, 30)));
      await p.processRecurringTransactions(now: DateTime(2028, 3, 30));
      expect(tanggal(), ['2028-1-30', '2028-2-29', '2028-3-30']);

      final r = berulang(RecurringFrequency.yearly, DateTime(2028, 2, 29));
      r.lastGenerated = DateTime(2028, 2, 29);
      expect(r.getNextOccurrence(), DateTime(2029, 2, 28));
      r.lastGenerated = DateTime(2031, 2, 28);
      expect(r.getNextOccurrence(), DateTime(2032, 2, 29));
    });

    test('kejadian pertama tepat sekali dan dibuka dua kali tidak menggandakan', () async {
      for (final f in RecurringFrequency.values) {
        await p.addRecurring(berulang(f, DateTime(2026, 12, 24, 9, 30), id: 'rec_${f.name}'));
      }
      final hari = DateTime(2026, 12, 24, 1);
      expect(await p.processRecurringTransactions(now: hari), 4);
      expect(await p.processRecurringTransactions(now: hari), 0);
      expect(p.transactions.map((t) => t.date).toSet(), {DateTime(2026, 12, 24, 9, 30)});

      final lagi = await buatProvider();
      expect(lagi.transactions.length, greaterThanOrEqualTo(4));
      expect(lagi.transactions.map((t) => t.id).toSet().length, lagi.transactions.length);
    });

    test('belum waktunya tidak dibuat', () async {
      await p.addRecurring(berulang(RecurringFrequency.monthly, DateTime(2027, 1, 5)));
      expect(await p.processRecurringTransactions(now: DateTime(2027, 1, 4)), 0);
    });

    test('tanggal akhir ikut dihitung walau dibuka sesudahnya', () async {
      await p.addRecurring(
        berulang(RecurringFrequency.weekly, DateTime(2027, 1, 1, 10), akhir: DateTime(2027, 1, 15)),
      );
      await p.processRecurringTransactions(now: DateTime(2027, 6, 1));
      expect(tanggal(), ['2027-1-1', '2027-1-8', '2027-1-15']);
      expect(p.recurringTransactions.single.hasNext, isFalse);
    });

    test('batas 1000 berlaku untuk semua, sisanya menyusul, id unik', () async {
      await p.addRecurring(berulang(RecurringFrequency.daily, DateTime(2024, 1, 1), id: 'a'));
      await p.addRecurring(berulang(RecurringFrequency.daily, DateTime(2024, 1, 1), id: 'b'));
      final now = DateTime(2025, 12, 31);
      expect(await p.processRecurringTransactions(now: now), 1000);
      expect(p.transactions.length, 1000);
      // 2 x 731 hari = 1462.
      expect(await p.processRecurringTransactions(now: now), 462);
      expect(await p.processRecurringTransactions(now: now), 0);
      expect(p.transactions.map((t) => t.id).toSet().length, p.transactions.length);
    });
  });

  group('cadangan', () {
    Future<void> isiData() async {
      await p.addTransaction(tx('t1', 1234567, DateTime(2026, 12, 24, 8, 1), note: catatanSulit));
      await p.addTransaction(tx('t2', 12.5, DateTime(2026, 11, 1), cat: 'c5'));
      await p.addRecurring(berulang(RecurringFrequency.monthly, DateTime(2027, 1, 31)));
      p.updateGoal(name: 'Motor \\ "baru"', target: 20000000, saved: 5000);
      p.setCurrency('EUR', '€');
    }

    Map<String, dynamic> tanpaWaktu(String json) => (jsonDecode(json) as Map<String, dynamic>)..remove('exportedAt');

    test('bolak-balik lewat berkas utuh', () async {
      await isiData();
      final berkas = utf8.encode(p.exportBackupData());
      final awal = tanpaWaktu(p.exportBackupData());

      await p.removeTransaction('t1');
      await p.removeTransaction('t2');
      await p.addTransaction(tx('lain', 1, DateTime(2026, 1, 1)));
      p.clearGoal();
      p.setCurrency('IDR', 'Rp');
      await p.settingsBox.put('sudah_donasi', '1');

      expect(await p.pulihkan(bacaCadangan(utf8.decode(berkas))), isTrue);
      expect(tanpaWaktu(p.exportBackupData()), awal);
      expect(p.transactions.firstWhere((t) => t.id == 't1').note, catatanSulit);
      expect(p.goalName, 'Motor \\ "baru"');
      expect(p.currencySymbol, '€');
      expect(p.settingsBox.get('sudah_donasi'), '1');
    });

    test('berkas tidak sah ditolak dan data lama utuh', () async {
      await isiData();
      final baik = p.exportBackupData();
      final awal = tanpaWaktu(baik);
      String ubah(void Function(Map<String, dynamic>) f) {
        final m = jsonDecode(baik) as Map<String, dynamic>;
        f(m);
        return jsonEncode(m);
      }

      final buruk = {
        'terpotong': baik.substring(0, baik.length ~/ 2),
        'asing': '{"nama": "bukan cadangan"}',
        'daftar': '[1,2]',
        'kosong': '',
        'versi baru': ubah((m) => m['version'] = 2),
        'kategori hilang': ubah((m) => m['transactions'][1]['categoryId'] = 'x'),
        'dompet hilang': ubah((m) => m['recurringTransactions'][0]['accountId'] = 'x'),
        'tipe salah di akhir': ubah((m) => m['settings']['goalTarget'] = 'banyak'),
        'id ganda': ubah((m) => m['transactions'][1]['id'] = m['transactions'][0]['id']),
        'tanpa transaksi': ubah((m) => m.remove('transactions')),
        'tanpa dompet': ubah((m) => m['accounts'] = []),
        'nominal tak hingga': baik.replaceFirst('1234567.0', '1e999'),
      };
      for (final e in buruk.entries) {
        expect(await p.importBackupData(e.value), isFalse, reason: e.key);
        expect(tanpaWaktu(p.exportBackupData()), awal, reason: e.key);
      }
      expect(
        () => bacaCadangan(buruk['versi baru']!),
        throwsA(isA<CadanganDitolak>().having((e) => e.pesan, 'pesan', contains('lebih baru'))),
      );
    });

    test('penulisan gagal di tengah: data lama kembali', () async {
      await isiData();
      final awal = tanpaWaktu(p.exportBackupData());
      final isi = bacaCadangan(jsonEncode({
        'version': 1,
        'categories': [
          {'id': 'z', 'name': 'Z', 'iconCodePoint': 1, 'colorValue': 1, 'type': 'expense'},
        ],
        'accounts': [
          {'id': 'zz', 'name': 'ZZ', 'iconCodePoint': 1},
        ],
        'transactions': <Object>[],
      }));
      // Kunci yang ditolak Hive: kategori dan dompet sudah tertulis saat ini gagal.
      isi.transactions['k' * 300] = tx('k', 1, DateTime(2026));

      expect(await p.pulihkan(isi), isFalse);
      expect(tanpaWaktu(p.exportBackupData()), awal);
    });
  });

  test('kategori dan dompet yang dipakai transaksi berulang tidak bisa dihapus', () async {
    await p.addAccount(Account(id: 'acc2', name: 'Bank', iconCodePoint: 1));
    await p.addRecurring(berulang(RecurringFrequency.monthly, DateTime(2030)));
    expect(await p.deleteCategory('c1'), isFalse);
    expect(await p.deleteAccount('acc1'), isFalse);
    expect(await p.deleteAccount('acc2'), isTrue);
  });

  test('saringan mingguan dan rentang tidak membawa hari di luar periode', () async {
    final hari = DateTime(2026, 12, 10);
    await p.addTransaction(tx('sebelum', 1, DateTime(2026, 12, 9, 23, 59)));
    await p.addTransaction(tx('awal', 10, hari));
    await p.addTransaction(tx('akhir', 100, DateTime(2026, 12, 12, 23, 59)));
    await p.addTransaction(tx('sesudah', 1000, DateTime(2026, 12, 13)));
    p.setDateFilter(DateFilterMode.custom, startDate: hari, endDate: DateTime(2026, 12, 12));
    expect(p.totalExpense, 110);
    expect(p.balanceLabel, 'Saldo 10/12 - 12/12');

    p.setDateFilter(DateFilterMode.weekly);
    final sekarang = DateTime.now();
    final senin = DateTime(sekarang.year, sekarang.month, sekarang.day - sekarang.weekday + 1);
    for (final t in p.transactions) {
      await p.removeTransaction(t.id);
    }
    await p.addTransaction(tx('lalu', 1, senin.subtract(const Duration(minutes: 1))));
    await p.addTransaction(tx('senin', 10, senin));
    await p.addTransaction(tx('minggu', 100, DateTime(senin.year, senin.month, senin.day + 6, 23, 59)));
    await p.addTransaction(tx('depan', 1000, DateTime(senin.year, senin.month, senin.day + 7)));
    expect(p.totalExpense, 110);

    p.setDateFilter(DateFilterMode.custom, startDate: sekarang, endDate: sekarang);
    expect(p.balanceLabel, 'Saldo hari ini');
  });

  test('CSV: urutan kolom sesuai judul dan catatan sulit tetap satu baris data', () async {
    await p.addTransaction(tx('t', 12.5, DateTime(2026, 12, 2), note: 'a;"b"\nc'));
    expect(
      p.generateCSV(specificMonth: DateTime(2026, 12)),
      'Tanggal;Akun;Kategori;Tipe;Nominal;Catatan\n'
      '2/12/2026;Dompet Utama;Makan;Pengeluaran;12.5;"a;""b""\nc"\n',
    );
  });

  test('Excel menyimpan uang sebagai angka dengan simbol mata uang pilihan', () async {
    p.setCurrency('MYR', 'RM');
    await p.addTransaction(tx('t', 1500, DateTime(2026, 12, 2)));
    await p.addTransaction(tx('u', 12.5, DateTime(2026, 12, 3)));
    final bytes = ExcelService.buildExcel(provider: p, month: DateTime(2026, 12))!;
    final sel = Excel.decodeBytes(bytes)['Laporan'].rows.expand((r) => r).whereType<Data>().toList();
    Data uang(num v) => sel.firstWhere((c) => switch (c.value) {
          IntCellValue(:final value) => value == v,
          DoubleCellValue(:final value) => value == v,
          _ => false,
        });
    expect(uang(1500).cellStyle!.numberFormat.formatCode, contains('"RM" #,##0'));
    expect(uang(12.5).cellStyle!.numberFormat.formatCode, contains('#,##0.00'));
    expect(sel.where((c) => '${c.value}'.startsWith('RM')), isEmpty);
  });

  test('panah tanggal menggeser seminggu, rentang pilihan, atau sebulan', () {
    p.setDateFilter(DateFilterMode.weekly);
    final awal = p.dateFilterLabel;
    p.changePeriod(1);
    final maju = p.dateFilterLabel;
    p.changePeriod(-1);
    expect(p.dateFilterLabel, awal);
    expect(maju, isNot(awal));

    p.setDateFilter(DateFilterMode.custom, startDate: DateTime(2026, 12, 21), endDate: DateTime(2026, 12, 24));
    p.changePeriod(1);
    expect(p.dateFilterLabel, '25/12 - 28/12');
    p.changePeriod(-2);
    expect(p.dateFilterLabel, '17/12 - 20/12');

    p.setDateFilter(DateFilterMode.monthly);
    final bulan = p.selectedMonthName;
    p.changePeriod(1);
    expect(p.selectedMonthName, isNot(bulan));
  });

  group('kabar versi', () {
    test('perbandingan per angka dan versi sama dengan pubspec', () {
      expect(lebihBaru('1.0.10', '1.0.9'), isTrue);
      expect(lebihBaru('1.0.0', '1.0.0'), isFalse);
      expect(lebihBaru('abc', '1.0.0'), isFalse);
      expect(File('pubspec.yaml').readAsStringSync(), contains('version: $versiAplikasi+'));
    });

    test('diam saat gagal, sekali sehari, ditutup sampai lebih baru', () async {
      final kotak = p.settingsBox;
      var panggilan = 0;
      var isi = 'bukan json';
      Future<String?> cek(int hari) => cekVersiBaru(kotak, sekarang: DateTime(2027, 1, hari), ambil: () async {
            panggilan++;
            return isi;
          });

      expect(await cek(1), isNull);
      isi = '{"adzan":"9.0.0"}';
      expect(await cek(2), isNull);
      isi = '{"fibud":"1.2.0"}';
      expect(await cek(3), '1.2.0');
      expect(await cek(3), '1.2.0');
      expect(panggilan, 3);
      await tutupKabarVersi(kotak, '1.2.0');
      expect(await cek(4), isNull);
      isi = '{"fibud":"1.2.1"}';
      expect(await cek(5), '1.2.1');
      expect(
        await cekVersiBaru(kotak, sekarang: DateTime(2027, 1, 6), ambil: () async => throw const SocketException('x')),
        '1.2.1',
      );
    });
  });
}
