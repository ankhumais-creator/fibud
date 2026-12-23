import 'package:flutter/services.dart';

/// Jembatan ke MainActivity.kt: pemilih berkas Android dan browser luar.
class Sistem {
  static const MethodChannel _saluran = MethodChannel('fibud/sistem');

  /// true = tersimpan, false = dibatalkan. Melempar kalau gagal menulis.
  static Future<bool> simpan(String nama, String mime, Uint8List isi) async =>
      await _saluran.invokeMethod<bool>('simpan', {'nama': nama, 'mime': mime, 'isi': isi}) ?? false;

  /// Isi berkas yang dipilih, atau null kalau dibatalkan.
  static Future<Uint8List?> buka() => _saluran.invokeMethod<Uint8List>('buka');

  /// Buka tautan https di browser luar. Tidak crash kalau tidak ada browser.
  static Future<void> alamat(String url) async {
    try {
      await _saluran.invokeMethod<bool>('alamat', url);
    } catch (_) {
      // Diam.
    }
  }
}
