import 'package:flutter/material.dart';
import '../models/models.dart';
import '../providers/wallet_provider.dart';

class TransactionListSheet extends StatelessWidget {
  final WalletProvider provider;
  final Function(TransactionItem) onTransactionTap;
  final String? filterCategoryId; // FILTER BARU

  const TransactionListSheet({
    super.key, 
    required this.provider,
    required this.onTransactionTap,
    this.filterCategoryId,
  });

  String _formatCurrency(double amount) {
    return "Rp ${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    // 1. Ambil data bulan ini
    var txList = provider.monthlyTransactions;
    
    // 2. Filter jika ada kategori dipilih
    if (filterCategoryId != null) {
      txList = txList.where((tx) => tx.categoryId == filterCategoryId).toList();
    }

    // 3. Urutkan
    final sortedTransactions = List<TransactionItem>.from(txList);
    sortedTransactions.sort((a, b) => b.date.compareTo(a.date));

    // Judul Dinamis (disabled - tidak digunakan saat ini)\n    // String listTitle = \"Riwayat Bulan Ini\";\n    // if (filterCategoryId != null) {\n    //   final cat = provider.getCategoryByIdOrNull(filterCategoryId!);\n    //   if (cat != null) listTitle = \"Riwayat ${cat.name}\";\n    // }

    return DraggableScrollableSheet(
      initialChildSize: 0.1, 
      minChildSize: 0.1,    
      maxChildSize: 0.7,   
      builder: (context, scrollController) {
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).colorScheme.onSurface;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black38 : Colors.black12,
                blurRadius: 10,
                offset: const Offset(0, -5),
              )
            ],
          ),
          child: Column(
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[600] : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Expanded(
                child: sortedTransactions.isEmpty 
                ? const Center(child: Text("Tidak ada transaksi", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    controller: scrollController,
                    itemCount: sortedTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = sortedTransactions[index];
                      // Gunakan getCategoryByIdOrNull untuk safety
                      final cat = provider.getCategoryByIdOrNull(tx.categoryId);
                      if (cat == null) return const SizedBox.shrink();

                      final isExpense = cat.type == TransactionType.expense;

                      return Dismissible(
                        key: Key(tx.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) {
                          provider.removeTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Transaksi dihapus"), duration: Duration(seconds: 1)),
                          );
                        },
                        child: InkWell(
                          onTap: () => onTransactionTap(tx),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: cat.color.withValues(alpha: 0.1),
                              child: Icon(cat.icon, color: cat.color, size: 20),
                            ),
                            title: Text(cat.name, style: TextStyle(fontWeight: FontWeight.w500, color: textColor)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (tx.note != null && tx.note!.isNotEmpty)
                                  Text(
                                    tx.note!,
                                    style: TextStyle(fontSize: 13, color: isDark ? Colors.grey[300] : Colors.black87, fontStyle: FontStyle.italic),
                                  ),
                                Text(
                                  "${tx.date.day} ${_monthName(tx.date.month)} • ${tx.date.hour}:${tx.date.minute.toString().padLeft(2, '0')}",
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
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
                          ),
                        ),
                      );
                    },
                  ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _monthName(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Ags", "Sep", "Okt", "Nov", "Des"];
    return months[month - 1];
  }
}