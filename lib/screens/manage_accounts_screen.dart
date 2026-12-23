import 'package:flutter/material.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class ManageAccountsScreen extends StatefulWidget {
  final WalletProvider provider;

  const ManageAccountsScreen({super.key, required this.provider});

  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderUpdate);
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderUpdate);
    super.dispose();
  }

  void _onProviderUpdate() {
    setState(() {});
  }

  void _showAccountDialog({Account? account}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AccountFormDialog(
        provider: widget.provider,
        existingAccount: account,
      ),
    );
  }

  void _confirmDelete(Account account) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Dompet?', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
        content: Text("Yakin mau hapus '${account.name}'?", style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7675),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(ctx);
              
              final bool success = await widget.provider.deleteAccount(account.id);
              navigator.pop();
              if (!success) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Masih dipakai di transaksi atau transaksi berulang, atau ini dompet satu-satunya.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('HAPUS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Kelola Dompet', style: TextStyle(color: textColor, fontWeight: FontWeight.w800)),
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: _buildAccountList(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: isDark ? Colors.white : const Color(0xFF2D3436),
        icon: Icon(Icons.add, color: isDark ? Colors.black : Colors.white),
        label: Text('Dompet Baru', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showAccountDialog(),
      ),
    );
  }

  Widget _buildAccountList() {
    final accounts = widget.provider.accounts;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    if (accounts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet_outlined, size: 60, color: Colors.grey[isDark ? 700 : 300]),
            const SizedBox(height: 10),
            Text('Belum ada dompet', style: TextStyle(color: Colors.grey[isDark ? 600 : 400])),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: accounts.length,
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) {
        final acc = accounts[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6C5CE7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(acc.icon, color: const Color(0xFF6C5CE7)),
            ),
            title: Text(acc.name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: Colors.grey),
                  onPressed: () => _showAccountDialog(account: acc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Color(0xFFFF7675)),
                  onPressed: () => _confirmDelete(acc),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AccountFormDialog extends StatefulWidget {
  final WalletProvider provider;
  final Account? existingAccount;

  const AccountFormDialog({
    super.key, 
    required this.provider, 
    this.existingAccount,
  });

  @override
  State<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends State<AccountFormDialog> {
  late TextEditingController _nameController;
  late IconData _selectedIcon;

  final List<IconData> _availableIcons = [
    Icons.wallet, Icons.credit_card, Icons.phone_android, Icons.savings,
    Icons.account_balance, Icons.payment, Icons.attach_money, Icons.local_atm,
    Icons.money, Icons.euro, Icons.currency_bitcoin, Icons.store,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingAccount?.name ?? '');
    _selectedIcon = widget.existingAccount?.icon ?? _availableIcons[0];
  }

  void _save() async {
    if (_nameController.text.isEmpty) return;
    if (widget.existingAccount == null) {
      final newAcc = Account.create(
        id: DateTime.now().toString(),
        name: _nameController.text,
        icon: _selectedIcon,
      );
      await widget.provider.addAccount(newAcc);
    } else {
      final updatedAcc = widget.existingAccount!.copyWith(
        name: _nameController.text,
        icon: _selectedIcon,
      );
      await widget.provider.updateAccount(updatedAcc);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final inputColor = isDark ? Colors.white10 : Colors.grey[50];

    return Dialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: EdgeInsets.only(bottom: bottomInset),
        constraints: const BoxConstraints(maxHeight: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.existingAccount == null ? 'Dompet Baru' : 'Ubah Dompet',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.grey),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    _buildLabel('Nama Dompet', textColor),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Bank BCA, GoPay',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        filled: true,
                        fillColor: inputColor,
                        prefixIcon: const Icon(Icons.label_outline, color: Colors.grey),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel('Pilih Ikon', textColor),
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: inputColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.grey[200]!),
                      ),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _availableIcons.length,
                        itemBuilder: (context, index) {
                          final icon = _availableIcons[index];
                          final isSelected = _selectedIcon == icon;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIcon = icon),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF6C5CE7) : cardColor,
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected ? null : Border.all(color: isDark ? Colors.white10 : Colors.grey[300]!),
                              ),
                              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 18),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : const Color(0xFF2D3436),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text('SIMPAN DOMPET', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: color.withValues(alpha: 0.7), fontSize: 12)),
    );
  }
}
