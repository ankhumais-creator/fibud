# FiBud

Catatan keuangan buat HP Android. Gratis, tanpa akun, datanya cuma di HP kamu.
Halaman proyek: https://kodokapp.com/fibud

## Fitur

- Catat uang masuk dan keluar, lengkap dengan kategori, dompet, tanggal, dan catatan.
- Grafik pengeluaran per kategori, batas anggaran per kategori, dan target tabungan.
- Transaksi berulang: harian, mingguan, bulanan, tahunan.
- Saringan bulanan, mingguan, atau rentang tanggal, dan pencarian.
- Cadangkan dan pulihkan lewat berkas JSON; ekspor satu bulan ke Excel atau CSV.
- Tema terang dan gelap; simbol mata uang Rp, $, EUR, S$, atau RM.

## Cadangan

Datanya cuma ada di HP. Aplikasi dicopot atau HP rusak tanpa cadangan? Datanya hilang.
Buka menu, pilih "Cadangkan dan pulihkan", lalu simpan berkasnya di tempat aman.
Berkasnya nggak dienkripsi, jadi siapa pun yang pegang bisa baca.

## Privasi

- Transaksi, nominal, kategori, dan catatan nggak pernah dikirim ke mana pun.
- Internet cuma dipakai buat dua hal: cek versi baru (paling banyak sekali sehari) dan hitungan
  pemakaian tanpa identitas (merek HP, versi Android, versi aplikasi). Build debug nggak mengirim hitungan.
- Izin aplikasinya cuma internet. Berkas dibaca dan disimpan lewat pemilih berkas Android.
- Cadangan bawaan Android (kalau diaktifkan di HP) bisa ikut menyalin data aplikasi.

## Membangun

Perlu Flutter dan Android SDK.

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi --no-tree-shake-icons
```

`--no-tree-shake-icons` wajib: ikon kategori dan dompet disimpan sebagai angka, jadi semua ikon harus ikut.

Kunci rilis dibaca dari `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`);
berkas itu tidak ikut git. Tanpa berkas itu, hasil rilis ditandatangani dengan kunci debug.

## Lisensi

MIT, lihat `LICENSE`.
