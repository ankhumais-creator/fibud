import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../providers/wallet_provider.dart';
import '../../services/cadangan.dart';
import '../../services/kabar_versi.dart';
import '../../services/simpan_berkas.dart';
import '../../services/sistem.dart';
import '../../screens/manage_accounts_screen.dart';
import '../../screens/manage_categories_screen.dart';
import '../../screens/manage_recurring_screen.dart';

/// Right-side drawer menu with settings and options
class SettingsDrawer extends StatelessWidget {
  final WalletProvider provider;
  final VoidCallback onExportTap;

  const SettingsDrawer({
    super.key,
    required this.provider,
    required this.onExportTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Drawer(
      backgroundColor: bgColor,
      width: MediaQuery.of(context).size.width * 0.85,
      child: SafeArea(
        child: Column(
          children: [
            // Header with user info
            _buildHeader(context, isDark, textColor),
            
            const Divider(height: 1),
            
            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // Filter Section
                  _buildSectionTitle('Filter & Tampilan', textColor),
                  _buildMenuItem(
                    context,
                    icon: Icons.calendar_month,
                    title: 'Filter Waktu',
                    subtitle: _getFilterModeName(provider.dateFilterMode),
                    color: const Color(0xFF6C5CE7),
                    onTap: () => _showFilterDialog(context, cardColor, textColor),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.attach_money,
                    title: 'Mata Uang',
                    subtitle: '${_getCurrencyName(provider.currencyCode)} (${provider.currencySymbol})',
                    color: const Color(0xFF00B894),
                    onTap: () => _showCurrencyDialog(context, cardColor, textColor),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Management Section
                  _buildSectionTitle('Kelola', textColor),
                  _buildMenuItem(
                    context,
                    icon: Icons.category_outlined,
                    title: 'Kelola Kategori',
                    subtitle: 'Tambah, ubah, hapus kategori',
                    color: const Color(0xFFFF7675),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ManageCategoriesScreen(provider: provider),
                      ));
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Kelola Dompet',
                    subtitle: 'Tambah, ubah, hapus dompet',
                    color: const Color(0xFFFDCB6E),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ManageAccountsScreen(provider: provider),
                      ));
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.repeat,
                    title: 'Transaksi Berulang',
                    subtitle: 'Kelola transaksi otomatis',
                    color: const Color(0xFF00CEC9),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ManageRecurringScreen(provider: provider),
                      ));
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Data Section
                  _buildSectionTitle('Data', textColor),
                  _buildMenuItem(
                    context,
                    icon: Icons.download_outlined,
                    title: 'Ekspor Data',
                    subtitle: 'Simpan ke file Excel/CSV',
                    color: const Color(0xFF0984E3),
                    onTap: () {
                      Navigator.pop(context);
                      onExportTap();
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.backup_outlined,
                    title: 'Cadangkan dan pulihkan',
                    subtitle: 'Data cuma ada di HP ini',
                    color: const Color(0xFF6C5CE7),
                    onTap: () => _showBackupRestoreDialog(context, cardColor, textColor),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // About Section
                  _buildSectionTitle('Lainnya', textColor),
                  _buildMenuItem(
                    context,
                    icon: Icons.volunteer_activism_outlined,
                    title: 'Dukung pakai donasi',
                    subtitle: 'Lewat QRIS, jumlahnya bebas',
                    color: const Color(0xFF00B894),
                    onTap: () => Sistem.alamat(alamatDukung),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.chat_bubble_outline,
                    title: 'Kirim saran',
                    subtitle: 'Buka halaman saran di browser',
                    color: const Color(0xFFFDCB6E),
                    onTap: () => Sistem.alamat(alamatSaran),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline,
                    title: 'Tentang FiBud',
                    subtitle: 'Versi $versiAplikasi',
                    color: const Color(0xFF74B9FF),
                    onTap: () => _showAboutDialog(context, cardColor, textColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'FiBud',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: textColor.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: textColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: textColor.withValues(alpha: 0.6),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: textColor.withValues(alpha: 0.3),
        size: 20,
      ),
      onTap: onTap,
    );
  }

  String _getFilterModeName(DateFilterMode mode) {
    switch (mode) {
      case DateFilterMode.monthly: return 'Bulanan';
      case DateFilterMode.weekly: return 'Mingguan';
      case DateFilterMode.custom: return 'Rentang tanggal';
    }
  }

  String _getCurrencyName(String code) {
    switch (code) {
      case 'IDR': return 'Rupiah';
      case 'USD': return 'US Dollar';
      case 'EUR': return 'Euro';
      case 'SGD': return 'Singapore Dollar';
      case 'MYR': return 'Malaysian Ringgit';
      default: return code;
    }
  }

  void _showCurrencyDialog(BuildContext context, Color cardColor, Color textColor) {
    final currencies = [
      {'code': 'IDR', 'name': 'Rupiah', 'symbol': 'Rp', 'selected': true},
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$', 'selected': false},
      {'code': 'EUR', 'name': 'Euro', 'symbol': '€', 'selected': false},
      {'code': 'SGD', 'name': 'Singapore Dollar', 'symbol': 'S\$', 'selected': false},
      {'code': 'MYR', 'name': 'Malaysian Ringgit', 'symbol': 'RM', 'selected': false},
    ];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00B894).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.attach_money, color: Color(0xFF00B894)),
                  ),
                  const SizedBox(width: 12),
                  Text('Pilih Mata Uang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                ],
              ),
              const SizedBox(height: 20),
              ...currencies.map((c) => _buildCurrencyOption(ctx, c, textColor)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyOption(BuildContext ctx, Map<String, dynamic> currency, Color textColor) {
    final isSelected = provider.currencyCode == currency['code'];
    return InkWell(
      onTap: () {
        Navigator.pop(ctx);
        provider.setCurrency(currency['code'] as String, currency['symbol'] as String);
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text('Mata uang diubah ke ${currency['name']}')),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00B894).withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF00B894) : textColor.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: textColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  currency['symbol'] as String,
                  style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(currency['name'] as String, style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
                  Text(currency['code'] as String, style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.6))),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF00B894), size: 22),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context, Color cardColor, Color textColor) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_month, color: Color(0xFF6C5CE7)),
                  ),
                  const SizedBox(width: 12),
                  Text('Pilih Filter Waktu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                ],
              ),
              const SizedBox(height: 20),
              _buildFilterOption(ctx, 'Bulanan', Icons.calendar_view_month, DateFilterMode.monthly, textColor),
              const SizedBox(height: 8),
              _buildFilterOption(ctx, 'Mingguan', Icons.calendar_view_week, DateFilterMode.weekly, textColor),
              const SizedBox(height: 8),
              _buildFilterOption(ctx, 'Pilih Rentang', Icons.date_range, DateFilterMode.custom, textColor, isCustom: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(BuildContext ctx, String title, IconData icon, DateFilterMode mode, Color textColor, {bool isCustom = false}) {
    final isSelected = provider.dateFilterMode == mode;
    return InkWell(
      onTap: () async {
        Navigator.pop(ctx);
        if (isCustom) {
          final picked = await showDateRangePicker(
            context: ctx,
            firstDate: DateTime(2020),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            initialDateRange: provider.customStartDate != null && provider.customEndDate != null
              ? DateTimeRange(start: provider.customStartDate!, end: provider.customEndDate!)
              : DateTimeRange(start: DateTime.now().subtract(const Duration(days: 7)), end: DateTime.now()),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(primary: const Color(0xFF6C5CE7)),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            provider.setDateFilter(DateFilterMode.custom, startDate: picked.start, endDate: picked.end);
          }
        } else {
          provider.setDateFilter(mode);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6C5CE7).withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF6C5CE7) : textColor.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF6C5CE7) : textColor.withValues(alpha: 0.6)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: TextStyle(color: textColor, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF6C5CE7), size: 20),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, Color cardColor, Color textColor) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text('FiBud', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 4),
              Text('Versi $versiAplikasi', style: TextStyle(color: textColor.withValues(alpha: 0.6))),
              const SizedBox(height: 16),
              Text(
                'Catatan keuangan pribadi yang simpel dan gampang dipakai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup', style: TextStyle(color: Color(0xFF6C5CE7))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBackupRestoreDialog(BuildContext context, Color cardColor, Color textColor) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.backup, color: Color(0xFF6C5CE7), size: 40),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Cadangkan dan pulihkan',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'Datanya cuma ada di HP ini. Aplikasi dicopot tanpa cadangan, datanya hilang.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _doBackup(context);
                  },
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Cadangkan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C5CE7),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _doRestore(context);
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Pulihkan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6C5CE7),
                    side: const BorderSide(color: Color(0xFF6C5CE7)),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _doBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context); // tutup laci supaya pesan hasilnya terlihat
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await simpanBerkas(
      messenger,
      nama: 'FiBud-cadangan-$today.json',
      mime: 'application/json',
      isi: () => utf8.encode(provider.exportBackupData()),
    );
  }

  Future<void> _doRestore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    Navigator.pop(context); // tutup laci

    final IsiCadangan isi;
    try {
      final bytes = await Sistem.buka();
      if (bytes == null) return;
      isi = bacaCadangan(utf8.decode(bytes));
    } on CadanganDitolak catch (e) {
      pesan(messenger, '${e.pesan} Data sekarang nggak berubah.', gagal: true);
      return;
    } on PlatformException catch (e) {
      if (e.code == 'sibuk') return;
      pesan(
        messenger,
        e.code == 'terlalu_besar'
            ? 'Berkasnya lebih dari 20 MB, jadi bukan cadangan FiBud.'
            : 'Berkasnya gagal dibaca. Coba pilih lagi.',
        gagal: true,
      );
      return;
    } catch (_) {
      // Bukan teks UTF-8.
      pesan(messenger, 'Ini bukan cadangan FiBud. Data sekarang nggak berubah.', gagal: true);
      return;
    }

    if (!navigator.mounted) return;
    final date = isi.tanggal;
    final dateText = date == null ? 'tidak diketahui' : DateFormat('d MMMM yyyy', 'id_ID').format(date);
    final yes = await showDialog<bool>(
      context: navigator.context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Pulihkan data?'),
        content: Text(
          'Data sekarang bakal diganti isi cadangan '
          '(${isi.transactions.length} transaksi, tanggal $dateText).',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C5CE7)),
            child: const Text('Pulihkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (yes != true) return;

    if (await provider.pulihkan(isi)) {
      pesan(messenger, 'Data sudah dipulihkan');
    } else {
      pesan(messenger, 'Gagal memulihkan. Data lama aman, coba kosongkan ruang di HP.', gagal: true);
    }
  }
}
