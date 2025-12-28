import 'package:flutter/material.dart';
import '../../providers/wallet_provider.dart';
import '../../screens/search_screen.dart';
import '../common/icon_button_widget.dart';
import '../transaction_list.dart';

/// Application header with account selector and action buttons
class AppHeader extends StatelessWidget {
  final WalletProvider provider;
  final VoidCallback onExportTap;
  final VoidCallback? onMenuTap;

  const AppHeader({
    super.key,
    required this.provider,
    required this.onExportTap,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = provider.isDark;
    final cardColor = Theme.of(context).cardColor;
    final iconColor = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _buildAccountDropdown(context, cardColor, iconColor),
          const Spacer(),
          IconButtonWidget(
            icon: isDark ? Icons.light_mode : Icons.dark_mode,
            onTap: () {
              TransactionListSheet.collapseSheet();
              provider.toggleTheme();
            },
            isDark: isDark,
          ),
          const SizedBox(width: 10),
          IconButtonWidget(
            icon: Icons.search,
            onTap: () {
              TransactionListSheet.collapseSheet();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SearchScreen(provider: provider)),
              );
            },
            isDark: isDark,
          ),
          const SizedBox(width: 10),
          IconButtonWidget(
            icon: Icons.menu,
            onTap: () {
              TransactionListSheet.collapseSheet();
              if (onMenuTap != null) onMenuTap!();
            },
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildAccountDropdown(BuildContext context, Color cardColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: provider.selectedAccountId == 'all' ? null : provider.selectedAccountId,
          dropdownColor: cardColor,
          hint: Row(
            children: [
              Icon(Icons.account_balance_wallet, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Text(
                'Semua',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: iconColor,
                ),
              ),
            ],
          ),
          icon: Icon(Icons.keyboard_arrow_down, size: 18, color: iconColor),
          isDense: true,
          items: [
            DropdownMenuItem(
              value: 'all',
              child: Text(
                'Semua Dompet',
                style: TextStyle(fontSize: 14, color: iconColor),
              ),
            ),
            ...provider.accounts.map(
              (acc) => DropdownMenuItem(
                value: acc.id,
                child: Text(
                  acc.name,
                  style: TextStyle(fontSize: 14, color: iconColor),
                ),
              ),
            ),
          ],
          onChanged: (val) {
            TransactionListSheet.collapseSheet();
            provider.selectAccount(val ?? 'all');
          },
        ),
      ),
    );
  }
}
