import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/models.dart';
import '../../providers/wallet_provider.dart';
import '../common/animated_fab.dart';

/// Action FABs for income and expense at the bottom of the screen
class ActionFabs extends StatelessWidget {
  final WalletProvider provider;
  final Function(TransactionType) onAddTransaction;

  const ActionFabs({
    super.key,
    required this.provider,
    required this.onAddTransaction,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate responsive bottom position (12% of screen + padding for sheet)
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomOffset = (screenHeight * 0.12) + 20; // 12% for sheet + 20px padding
    
    return Positioned(
      bottom: bottomOffset,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedFab(
            label: 'Keluar',
            amount: provider.totalExpense,
            color: AppColors.expense,
            icon: Icons.remove,
            onTap: () => onAddTransaction(TransactionType.expense),
          ),
          AnimatedFab(
            label: 'Masuk',
            amount: provider.totalIncome,
            color: AppColors.income,
            icon: Icons.add,
            onTap: () => onAddTransaction(TransactionType.income),
          ),
        ],
      ),
    );
  }
}
