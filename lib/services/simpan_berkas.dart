import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import 'sistem.dart';

/// Simpan lewat pemilih berkas, lalu kabarkan hasil yang sebenarnya. Dibatalkan = diam.
Future<void> simpanBerkas(
  ScaffoldMessengerState messenger, {
  required String nama,
  required String mime,
  required Uint8List Function() isi,
}) async {
  try {
    if (!await Sistem.simpan(nama, mime, isi())) return;
    pesan(messenger, 'Tersimpan');
  } on PlatformException catch (e) {
    if (e.code == 'sibuk') return;
    pesan(messenger, 'Gagal simpan. Coba folder lain atau kosongkan ruang HP.', gagal: true);
  } catch (_) {
    pesan(messenger, 'Gagal simpan. Coba folder lain atau kosongkan ruang HP.', gagal: true);
  }
}

void pesan(ScaffoldMessengerState messenger, String teks, {bool gagal = false}) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(teks, style: const TextStyle(color: Colors.white)),
        backgroundColor: gagal ? AppColors.expense : AppColors.income,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
