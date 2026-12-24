import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';

/// Harus sama dengan `version` di pubspec.yaml (dijaga oleh tes).
const String versiAplikasi = '1.0.1';

const String alamatDukung = 'https://kodokapp.com/dukung';
const String alamatProyek = 'https://kodokapp.com/fibud';
const String alamatSaran = 'https://kodokapp.com/saran?app=fibud&v=$versiAplikasi';

const String _alamatVersi = 'https://kodokapp.com/downloads/versi.json';

/// Perbandingan per angka: 1.0.10 lebih baru dari 1.0.9. Isi tidak valid = false.
bool lebihBaru(String calon, String acuan) {
  final a = _angka(calon), b = _angka(acuan);
  if (a == null || b == null) return false;
  for (var i = 0; i < a.length || i < b.length; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x > y;
  }
  return false;
}

List<int>? _angka(String versi) {
  if (!RegExp(r'^\d{1,6}(\.\d{1,6})*$').hasMatch(versi)) return null;
  return versi.split('.').map(int.parse).toList();
}

Future<String> _unduh() async {
  final klien = HttpClient();
  try {
    final permintaan = await klien.getUrl(Uri.parse(_alamatVersi));
    final jawab = await permintaan.close();
    if (jawab.statusCode != 200) throw const HttpException('bukan 200');
    return await jawab.transform(utf8.decoder).join();
  } finally {
    klien.close(force: true);
  }
}

/// Versi baru yang perlu dikabarkan, atau null. Internet dicek paling banyak sekali per hari;
/// semua kegagalan diam.
Future<String?> cekVersiBaru(Box kotak, {Future<String> Function()? ambil, DateTime? sekarang}) async {
  try {
    final hariIni = (sekarang ?? DateTime.now()).toIso8601String().substring(0, 10);

    if (kotak.get('kabar_versi_cek') != hariIni) {
      await kotak.put('kabar_versi_cek', hariIni);
      try {
        final isi = await (ambil ?? _unduh)().timeout(const Duration(seconds: 8));
        final versi = (jsonDecode(isi) as Map)['fibud'];
        if (versi is String) await kotak.put('kabar_versi_terbaru', versi);
      } catch (_) {
        // Tanpa internet atau isi tidak valid: pakai hasil sebelumnya.
      }
    }

    final terbaru = kotak.get('kabar_versi_terbaru');
    if (terbaru is! String || !lebihBaru(terbaru, versiAplikasi)) return null;
    final ditutup = kotak.get('kabar_versi_ditutup');
    if (ditutup is String && !lebihBaru(terbaru, ditutup)) return null;
    return terbaru;
  } catch (_) {
    return null;
  }
}

Future<void> tutupKabarVersi(Box kotak, String versi) async {
  try {
    await kotak.put('kabar_versi_ditutup', versi);
  } catch (_) {
    // Penyimpanan gagal: baris hanya hilang untuk pembukaan ini.
  }
}
