import 'package:flutter/material.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class SearchScreen extends StatefulWidget {
  final WalletProvider provider;

  const SearchScreen({super.key, required this.provider});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<TransactionItem> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchResults = widget.provider.searchTransactions(query);
    });
  }

  String _formatCurrency(double amount) {
    return "Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  String _formatFullDate(DateTime date) {
    const months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 1,
        iconTheme: IconThemeData(color: textColor),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: "Cari (Kategori, Catatan, Harga)...",
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear, color: textColor),
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
            ),
        ],
      ),
      body: _searchController.text.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 80, color: isDark ? Colors.grey[700] : Colors.grey[200]),
                  const SizedBox(height: 10),
                  Text("Ketik untuk mencari riwayat transaksi", style: TextStyle(color: Colors.grey[isDark ? 400 : 600])),
                ],
              ),
            )
          : _searchResults.isEmpty
              ? const Center(child: Text("Tidak ditemukan transaksi"))
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    // Urutkan dari yang terbaru (di dalam UI builder agar simple)
                    _searchResults.sort((a, b) => b.date.compareTo(a.date));
                    
                    final tx = _searchResults[index];
                    final cat = widget.provider.getCategoryByIdOrNull(tx.categoryId);
                    if (cat == null) return const SizedBox.shrink();

                    final isExpense = cat.type == TransactionType.expense;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: cat.color.withValues(alpha: 0.1),
                        child: Icon(cat.icon, color: cat.color, size: 20),
                      ),
                      title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (tx.note != null && tx.note!.isNotEmpty)
                            Text(tx.note!, style: const TextStyle(color: Colors.black87)),
                          Text(
                            _formatFullDate(tx.date), // Tampilkan tanggal lengkap karena ini pencarian global
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: Text(
                        "${isExpense ? '-' : '+'} ${_formatCurrency(tx.amount)}",
                        style: TextStyle(
                          color: isExpense ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}