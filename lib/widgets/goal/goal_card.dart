import 'package:flutter/material.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/wallet_provider.dart';
import 'empty_goal_card.dart';
import 'glowing_goal_card.dart';
import 'goal_card_content.dart';

/// Main goal card wrapper that shows appropriate state
class GoalCard extends StatelessWidget {
  final WalletProvider provider;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onCreateGoal;
  final VoidCallback onCelebrate;

  const GoalCard({
    super.key,
    required this.provider,
    required this.isDark,
    required this.onTap,
    required this.onCreateGoal,
    required this.onCelebrate,
  });

  @override
  Widget build(BuildContext context) {
    // Check if there's no goal set
    if (!provider.hasGoal) {
      return EmptyGoalCard(
        isDark: isDark,
        onTap: onCreateGoal,
      );
    }

    final goalName = provider.goalName;
    final goalTarget = provider.goalTargetAmount;
    final goalSaved = provider.goalSavedAmount;
    final progress = provider.goalProgress;
    final isComplete = progress >= 1.0;

    // Wrapper with glow effect for 100% completion
    if (isComplete) {
      return GlowingGoalCard(
        isDark: isDark,
        goalName: goalName,
        goalTarget: goalTarget,
        goalSaved: goalSaved,
        progress: progress,
        onTap: onTap,
        onCelebrate: onCelebrate,
        formatCurrency: CurrencyFormatter.formatCompact,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3436) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: GoalCardContent(
          isDark: isDark,
          goalName: goalName,
          goalTarget: goalTarget,
          goalSaved: goalSaved,
          progress: progress,
        ),
      ),
    );
  }
}
