import 'package:flutter/material.dart';
import '../../providers/wallet_provider.dart';

/// Date/month navigation widget
class DateNavigator extends StatelessWidget {
  final WalletProvider provider;
  final bool isDark;

  const DateNavigator({
    super.key,
    required this.provider,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 50),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey[200],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.chevron_left,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => provider.changePeriod(-1),
          ),
          Text(
            provider.dateFilterLabel.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => provider.changePeriod(1),
          ),
        ],
      ),
    );
  }
}

