import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../services/kabar_versi.dart';
import '../../services/sistem.dart';

/// Satu baris kecil "Versi x tersedia" di layar utama.
class BarisKabarVersi extends StatelessWidget {
  final String versi;
  final VoidCallback onTutup;

  const BarisKabarVersi({super.key, required this.versi, required this.onTutup});

  @override
  Widget build(BuildContext context) {
    final warnaTeks = Theme.of(context).colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Versi $versi tersedia',
              style: TextStyle(fontSize: 13, color: warnaTeks.withValues(alpha: 0.8)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => Sistem.alamat(alamatProyek),
            child: const Text(
              'Unduh',
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: onTutup,
            icon: Icon(Icons.close, size: 18, color: warnaTeks.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }
}
