import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_colors.dart';
import '../../services/kabar_versi.dart';
import '../../services/sistem.dart';

const String kunciSudahDonasi = 'sudah_donasi';

/// Popup donasi: sekali tiap aplikasi dibuka, sampai pengguna menekan "Aku sudah donasi".
class PopupDonasi {
  bool _selesai = false; // sudah tampil (atau tidak perlu) pada pembukaan ini

  /// Tampilkan kalau layar utama sedang paling depan; kalau tidak, panggil lagi nanti.
  /// [adaYangTerbuka] = laci atau lembar di layar utama sedang terbuka.
  void coba(BuildContext context, Box kotak, {bool adaYangTerbuka = false}) {
    if (_selesai || adaYangTerbuka || ModalRoute.of(context)?.isCurrent == false) return;
    _selesai = true;
    try {
      if (kotak.get(kunciSudahDonasi) == '1') return;
    } catch (_) {
      // Penyimpanan tidak terbaca: anggap belum berdonasi.
    }
    showDialog<void>(context: context, builder: (_) => _IsiPopup(kotak));
  }
}

class _IsiPopup extends StatelessWidget {
  final Box kotak;

  const _IsiPopup(this.kotak);

  Future<void> _tandai(BuildContext context) async {
    Navigator.of(context).pop();
    try {
      await kotak.put(kunciSudahDonasi, '1');
    } catch (_) {
      // Gagal menyimpan: popup muncul lagi lain kali.
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaTeks = Theme.of(context).colorScheme.onSurface;
    final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    const ukuran = Size.fromHeight(48);

    return Dialog(
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.volunteer_activism, color: AppColors.primary, size: 36),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Aplikasi ini gratis',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: warnaTeks),
              ),
              const SizedBox(height: 8),
              Text(
                'Kalau kepake, boleh dukung pakai donasi. Jumlahnya bebas.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.5, color: warnaTeks.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                autofocus: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  Sistem.alamat(alamatDukung);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: ukuran,
                  shape: bentuk,
                ),
                child: const Text('Donasi lewat QRIS', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: warnaTeks,
                  side: BorderSide(color: warnaTeks.withValues(alpha: 0.25)),
                  minimumSize: ukuran,
                  shape: bentuk,
                ),
                child: const Text('Nanti aja', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => _tandai(context),
                style: TextButton.styleFrom(
                  foregroundColor: warnaTeks.withValues(alpha: 0.7),
                  minimumSize: ukuran,
                  shape: bentuk,
                ),
                child: const Text('Aku sudah donasi', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
