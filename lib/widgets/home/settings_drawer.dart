import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/drive_backup_service.dart';
import '../../screens/manage_accounts_screen.dart';
import '../../screens/manage_categories_screen.dart';
import '../../screens/manage_recurring_screen.dart';

/// Right-side drawer menu with settings and options
class SettingsDrawer extends StatelessWidget {
  final WalletProvider provider;
  final AuthProvider authProvider;
  final VoidCallback onExportTap;

  const SettingsDrawer({
    super.key,
    required this.provider,
    required this.authProvider,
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
                  // Account Section
                  _buildSectionTitle('Akun', textColor),
                  authProvider.isLoggedIn
                    ? _buildMenuItem(
                        context,
                        icon: Icons.logout,
                        title: 'Logout',
                        subtitle: authProvider.email,
                        color: const Color(0xFFFF7675),
                        onTap: () => _showLogoutDialog(context, cardColor, textColor),
                      )
                    : _buildMenuItem(
                        context,
                        icon: Icons.person_outline,
                        title: 'Login dengan Google',
                        subtitle: 'Sinkronisasi data ke cloud',
                        color: const Color(0xFF4285F4),
                        onTap: () => _showLoginDialog(context, cardColor, textColor),
                      ),
                  
                  const SizedBox(height: 16),
                  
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
                    subtitle: 'Tambah, edit, hapus kategori',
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
                    subtitle: 'Tambah, edit, hapus dompet',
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
                    title: 'Backup & Restore',
                    subtitle: 'Cadangkan atau pulihkan data',
                    color: const Color(0xFF6C5CE7),
                    onTap: () => _showBackupRestoreDialog(context, cardColor, textColor),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // About Section
                  _buildSectionTitle('Lainnya', textColor),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline,
                    title: 'Tentang FiBud',
                    subtitle: 'Versi 1.0.0',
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
    final isLoggedIn = authProvider.isLoggedIn;
    
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Avatar
          isLoggedIn && authProvider.photoURL != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  authProvider.photoURL!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => _buildDefaultAvatar(),
                ),
              )
            : _buildDefaultAvatar(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLoggedIn ? authProvider.displayName : 'Pengguna',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLoggedIn ? authProvider.email : 'Belum login',
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor.withValues(alpha: 0.6),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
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

  Widget _buildDefaultAvatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 30),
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
      case DateFilterMode.monthly: return "Bulanan";
      case DateFilterMode.weekly: return "Mingguan";
      case DateFilterMode.custom: return "Rentang Kustom";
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

  void _showLoginDialog(BuildContext context, Color cardColor, Color textColor) {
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
                  color: const Color(0xFF4285F4).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.account_circle, color: Color(0xFF4285F4), size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                'Login dengan Google',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                'Sinkronisasi data Anda ke cloud untuk backup otomatis',
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final success = await authProvider.signInWithGoogle();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success 
                          ? 'Login berhasil! Selamat datang ${authProvider.displayName}'
                          : authProvider.errorMessage ?? 'Login dibatalkan'),
                        backgroundColor: success ? const Color(0xFF00B894) : const Color(0xFFFF7675),
                      ),
                    );
                  }
                },
                icon: Image.network(
                  'https://www.google.com/favicon.ico',
                  width: 20,
                  height: 20,
                  errorBuilder: (ctx, err, stack) => const Icon(Icons.g_mobiledata, size: 20),
                ),
                label: const Text('Lanjutkan dengan Google'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, Color cardColor, Color textColor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout', style: TextStyle(color: textColor)),
        content: Text(
          'Apakah Anda yakin ingin logout dari ${authProvider.email}?',
          style: TextStyle(color: textColor.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await authProvider.signOut();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Berhasil logout'),
                    backgroundColor: Color(0xFF00B894),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7675),
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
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
              Text('Versi 1.0.0', style: TextStyle(color: textColor.withValues(alpha: 0.6))),
              const SizedBox(height: 16),
              Text(
                'Aplikasi pencatat keuangan pribadi yang simpel dan mudah digunakan.',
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

  void _showComingSoonDialog(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature akan segera hadir!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.backup, color: Color(0xFF6C5CE7), size: 40),
                ),
                const SizedBox(height: 20),
                Text(
                  'Backup & Restore',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pilih metode backup atau restore',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 24),
                
                // === Google Drive Section ===
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4285F4).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF4285F4).withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Image.network(
                            'https://www.google.com/drive/images/drive_icon.png',
                            width: 24,
                            height: 24,
                            errorBuilder: (ctx, err, stack) => const Icon(Icons.cloud, color: Color(0xFF4285F4), size: 24),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Google Drive',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!authProvider.isLoggedIn)
                        Text(
                          'Login untuk backup ke Google Drive',
                          style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 12),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _doGoogleDriveBackup(context);
                                },
                                icon: const Icon(Icons.cloud_upload, size: 18),
                                label: const Text('Backup'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4285F4),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await _doGoogleDriveRestore(context);
                                },
                                icon: const Icon(Icons.cloud_download, size: 18),
                                label: const Text('Restore'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF4285F4),
                                  side: const BorderSide(color: Color(0xFF4285F4)),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // === Local File Section ===
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF6C5CE7).withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.folder, color: Color(0xFF6C5CE7), size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'File Lokal',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await _doBackup(context);
                              },
                              icon: const Icon(Icons.upload_file, size: 18),
                              label: const Text('Backup'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C5CE7),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await _doRestore(context);
                              },
                              icon: const Icon(Icons.download, size: 18),
                              label: const Text('Restore'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF6C5CE7),
                                side: const BorderSide(color: Color(0xFF6C5CE7)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
    try {
      final backupData = provider.exportBackupData();
      final now = DateTime.now();
      final fileName = 'fibud_backup_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}.json';
      
      // Get downloads directory
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(backupData);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup berhasil disimpan ke: $fileName'),
            backgroundColor: const Color(0xFF00B894),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Salin Path',
              textColor: Colors.white,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: file.path));
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal backup: $e'),
            backgroundColor: const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _doRestore(BuildContext context) async {
    try {
      // Show file picker dialog with list of backup files
      final directory = await getApplicationDocumentsDirectory();
      final files = directory.listSync().whereType<File>().where((f) => f.path.endsWith('.json') && f.path.contains('fibud_backup')).toList();
      
      if (files.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada file backup ditemukan'),
              backgroundColor: Color(0xFFFF7675),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // Sort by name (newest first)
      files.sort((a, b) => b.path.compareTo(a.path));

      if (!context.mounted) return;
      
      final cardColor = Theme.of(context).cardColor;
      final textColor = Theme.of(context).colorScheme.onSurface;
      
      // Show file selection dialog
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
                Text(
                  'Pilih File Backup',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: files.length,
                    itemBuilder: (context, index) {
                      final file = files[index];
                      final fileName = file.path.split(Platform.pathSeparator).last;
                      return ListTile(
                        leading: const Icon(Icons.insert_drive_file, color: Color(0xFF6C5CE7)),
                        title: Text(fileName, style: TextStyle(color: textColor, fontSize: 13)),
                        onTap: () async {
                          Navigator.pop(ctx);
                          await _confirmRestore(context, file);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmRestore(BuildContext context, File file) async {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Restore', style: TextStyle(color: textColor)),
        content: Text(
          'Semua data saat ini akan diganti dengan data dari backup. Lanjutkan?',
          style: TextStyle(color: textColor.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final jsonString = await file.readAsString();
                final success = await provider.importBackupData(jsonString);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Data berhasil dipulihkan!' : 'Gagal memulihkan data'),
                      backgroundColor: success ? const Color(0xFF00B894) : const Color(0xFFFF7675),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: const Color(0xFFFF7675),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
            ),
            child: const Text('Restore', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _doGoogleDriveBackup(BuildContext context) async {
    final driveService = DriveBackupService(authProvider.googleSignIn);
    
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF4285F4)),
      ),
    );
    
    try {
      final backupData = provider.exportBackupData();
      final result = await driveService.backupToGoogleDrive(backupData);
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: result.success ? const Color(0xFF00B894) : const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _doGoogleDriveRestore(BuildContext context) async {
    final driveService = DriveBackupService(authProvider.googleSignIn);
    
    // Check if backup exists first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF4285F4)),
      ),
    );
    
    try {
      final backupInfo = await driveService.getBackupInfo();
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        
        if (backupInfo == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada backup ditemukan di Google Drive'),
              backgroundColor: Color(0xFFFF7675),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        
        // Show confirmation dialog
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).colorScheme.onSurface;
        final lastBackup = backupInfo.modifiedTime != null 
            ? '${backupInfo.modifiedTime!.day}/${backupInfo.modifiedTime!.month}/${backupInfo.modifiedTime!.year}'
            : 'Tidak diketahui';
        
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Restore dari Google Drive', style: TextStyle(color: textColor)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Backup terakhir: $lastBackup',
                  style: TextStyle(color: textColor.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 12),
                Text(
                  'Semua data saat ini akan diganti. Lanjutkan?',
                  style: TextStyle(color: textColor.withValues(alpha: 0.7)),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _executeGoogleDriveRestore(context, driveService);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                ),
                child: const Text('Restore', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _executeGoogleDriveRestore(BuildContext context, DriveBackupService driveService) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF4285F4)),
      ),
    );
    
    try {
      final result = await driveService.restoreFromGoogleDrive();
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        
        if (result.success && result.jsonData != null) {
          final importSuccess = await provider.importBackupData(result.jsonData!);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(importSuccess ? 'Data berhasil dipulihkan!' : 'Gagal memulihkan data'),
              backgroundColor: importSuccess ? const Color(0xFF00B894) : const Color(0xFFFF7675),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: const Color(0xFFFF7675),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFFF7675),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
