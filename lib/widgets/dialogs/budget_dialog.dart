import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/models.dart';
import '../../providers/wallet_provider.dart';

/// Dialog for setting category budget
class BudgetDialog {
  static void show(
    BuildContext context, {
    required Category category,
    required WalletProvider provider,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final TextEditingController controller = TextEditingController(
      text: category.budget > 0 ? category.budget.toInt().toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Set Anggaran: ${category.name}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            labelText: 'Batas Anggaran Bulanan (${CurrencyFormatter.symbol})',
            hintText: 'Contoh: 1000000',
            hintStyle: TextStyle(color: Colors.grey[600]),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey,
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.blueAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('BATAL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 0;
              provider.setCategoryBudget(category.id, val);
              Navigator.pop(ctx);
            },
            child: const Text('SIMPAN'),
          ),
        ],
      ),
    );
  }
}
