import 'dart:convert';

import '../models/models.dart';

/// Berkas cadangan ditolak; [pesan] ditampilkan ke pengguna.
class CadanganDitolak implements Exception {
  final String pesan;
  const CadanganDitolak(this.pesan);

  @override
  String toString() => pesan;
}

/// Isi cadangan yang sudah diubah seluruhnya menjadi objek dan sah.
class IsiCadangan {
  final Map<String, Category> categories;
  final Map<String, Account> accounts;
  final Map<String, TransactionItem> transactions;
  final Map<String, RecurringTransaction> recurring;
  final Map<String, dynamic> settings;
  final DateTime? tanggal;

  const IsiCadangan._(
    this.categories,
    this.accounts,
    this.transactions,
    this.recurring,
    this.settings,
    this.tanggal,
  );
}

const _bukanCadangan = CadanganDitolak('Berkas ini bukan cadangan FiBud, atau isinya rusak.');

/// Baca berkas cadangan (version 1). Melempar [CadanganDitolak] kalau ada satu saja yang tidak sah;
/// data di HP belum disentuh sama sekali.
IsiCadangan bacaCadangan(String teks) {
  try {
    final data = jsonDecode(teks.startsWith('\uFEFF') ? teks.substring(1) : teks) as Map<String, dynamic>;
    final versi = data['version'];
    if (versi is int && versi > 1) {
      throw const CadanganDitolak(
        'Cadangan ini dari FiBud versi lebih baru. Perbarui aplikasinya dulu.',
      );
    }
    if (versi != 1) throw _bukanCadangan;

    final categories = _daftar(
      data['categories'],
      (m) => Category(
        id: m['id'] as String,
        name: m['name'] as String,
        iconCodePoint: m['iconCodePoint'] as int,
        colorValue: m['colorValue'] as int,
        type: switch (m['type']) {
          'expense' => TransactionType.expense,
          'income' => TransactionType.income,
          _ => throw _bukanCadangan,
        },
        budget: m['budget'] == null ? 0 : _angka(m['budget']),
      ),
      (c) => c.id,
    );
    final accounts = _daftar(
      data['accounts'],
      (m) => Account(
        id: m['id'] as String,
        name: m['name'] as String,
        iconCodePoint: m['iconCodePoint'] as int,
      ),
      (a) => a.id,
    );
    if (accounts.isEmpty) throw _bukanCadangan;

    void cekRujukan(String categoryId, String accountId) {
      if (!categories.containsKey(categoryId) || !accounts.containsKey(accountId)) {
        throw const CadanganDitolak(
          'Cadangan rusak: ada transaksi yang kategori atau dompetnya nggak ada.',
        );
      }
    }

    final transactions = _daftar(
      data['transactions'],
      (m) {
        final tx = TransactionItem(
          id: m['id'] as String,
          amount: _angka(m['amount']),
          date: DateTime.parse(m['date'] as String),
          categoryId: m['categoryId'] as String,
          accountId: m['accountId'] as String,
          note: m['note'] as String?,
        );
        cekRujukan(tx.categoryId, tx.accountId);
        return tx;
      },
      (t) => t.id,
    );
    final recurring = _daftar(
      data['recurringTransactions'] ?? const [],
      (m) {
        final r = RecurringTransaction(
          id: m['id'] as String,
          name: m['name'] as String,
          amount: _angka(m['amount']),
          categoryId: m['categoryId'] as String,
          accountId: m['accountId'] as String,
          note: m['note'] as String?,
          frequency: RecurringFrequency.values[m['frequency'] as int],
          startDate: DateTime.parse(m['startDate'] as String),
          endDate: m['endDate'] == null ? null : DateTime.parse(m['endDate'] as String),
          lastGenerated: DateTime.parse(m['lastGenerated'] as String),
          isActive: m['isActive'] as bool? ?? true,
        );
        cekRujukan(r.categoryId, r.accountId);
        return r;
      },
      (r) => r.id,
    );

    final s = data['settings'] as Map<String, dynamic>?;
    final settings = <String, dynamic>{
      if (s != null) ...{
        'isDark': s['isDark'] as bool? ?? false,
        'currencyCode': s['currencyCode'] as String? ?? 'IDR',
        'currencySymbol': s['currencySymbol'] as String? ?? 'Rp',
        'goalName': s['goalName'] as String? ?? '',
        'goalTarget': s['goalTarget'] == null ? 0.0 : _angka(s['goalTarget']),
        'goalSaved': s['goalSaved'] == null ? 0.0 : _angka(s['goalSaved']),
      },
    };

    final tanggal = data['exportedAt'];
    return IsiCadangan._(
      categories,
      accounts,
      transactions,
      recurring,
      settings,
      tanggal is String ? DateTime.tryParse(tanggal) : null,
    );
  } on CadanganDitolak {
    rethrow;
  } catch (_) {
    // JSON terpotong, tipe salah, isian hilang, dan sebagainya.
    throw _bukanCadangan;
  }
}

double _angka(dynamic nilai) {
  final angka = (nilai as num).toDouble();
  if (!angka.isFinite) throw _bukanCadangan;
  return angka;
}

Map<String, T> _daftar<T>(
  dynamic isi,
  T Function(Map<String, dynamic>) buat,
  String Function(T) id,
) {
  final hasil = <String, T>{};
  for (final m in isi as List) {
    final objek = buat(m as Map<String, dynamic>);
    final kunci = id(objek);
    // Kunci Hive: ASCII, paling panjang 255. Id ganda akan menimpa data diam-diam.
    final sah = kunci.isNotEmpty &&
        kunci.length <= 200 &&
        kunci.codeUnits.every((c) => c < 128) &&
        !hasil.containsKey(kunci);
    if (!sah) throw _bukanCadangan;
    hasil[kunci] = objek;
  }
  return hasil;
}
