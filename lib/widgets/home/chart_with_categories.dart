import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../providers/wallet_provider.dart';
import '../donut_chart.dart';

/// Chart widget with categories positioned around it
class ChartWithCategories extends StatelessWidget {
  final Map<String, double> expenseData;
  final bool isDark;
  final String centerLabel;
  final String centerValue;
  final Color centerColor;
  final BoxConstraints constraints;
  final WalletProvider provider;
  final String? selectedCategoryId;
  final Function(String?) onCategorySelected;
  final Function(Category) onCategoryLongPress;
  final AnimationController gridAnimController;

  const ChartWithCategories({
    super.key,
    required this.expenseData,
    required this.isDark,
    required this.centerLabel,
    required this.centerValue,
    required this.centerColor,
    required this.constraints,
    required this.provider,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.onCategoryLongPress,
    required this.gridAnimController,
  });

  @override
  Widget build(BuildContext context) {
    final categories = provider.categories
        .where((c) => c.type == TransactionType.expense)
        .toList();
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    // Calculate sizes
    final availableWidth = constraints.maxWidth;
    final availableHeight = constraints.maxHeight;
    final centerX = availableWidth / 2;
    // Adjust centerY to prevent bottom overflow (reduced from -100 to -80)
    final centerY = availableHeight / 2 - 80;

    // Chart size - slightly reduced
    final chartSize = min(availableWidth * 0.48, availableHeight * 0.42);

    // Radius for category items - reduced to prevent overflow
    final categoryRadius = chartSize / 2 + 55;

    // Icon size
    const iconSize = 48.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // DONUT CHART at center
        Positioned(
          left: centerX - chartSize / 2,
          top: centerY - chartSize / 2,
          width: chartSize,
          height: chartSize,
          child: DonutChartWidget(
            data: expenseData,
            categories: provider.categories,
            total: provider.totalExpense,
            selectedCategoryId: selectedCategoryId,
            onCategorySelected: onCategorySelected,
          ),
        ),

        // CENTER LABEL
        Positioned(
          left: 0,
          right: 0,
          top: centerY - 30,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: GestureDetector(
              key: ValueKey(centerLabel),
              onTap: () => onCategorySelected(null),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel.toUpperCase(),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    centerValue,
                    style: TextStyle(
                      color: centerColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // CATEGORY ITEMS
        ..._buildCategoryItems(
          categories,
          centerX,
          centerY,
          categoryRadius,
          iconSize,
          cardColor,
          textColor,
        ),
      ],
    );
  }

  List<Widget> _buildCategoryItems(
    List<Category> categories,
    double centerX,
    double centerY,
    double categoryRadius,
    double iconSize,
    Color cardColor,
    Color textColor,
  ) {
    final activeCategories = categories
        .where((c) => (expenseData[c.id] ?? 0) > 0)
        .toList()
      ..sort((a, b) => (expenseData[b.id] ?? 0).compareTo(expenseData[a.id] ?? 0));

    final total = provider.totalExpense;

    if (total == 0) return <Widget>[];

    double currentAngle = -pi / 2;

    return activeCategories.map((cat) {
      final amount = expenseData[cat.id] ?? 0;
      final sweepAngle = (amount / total) * 2 * pi;
      final midAngle = currentAngle + (sweepAngle / 2);

      final x = centerX + categoryRadius * cos(midAngle) - iconSize / 2;
      final y = centerY + categoryRadius * sin(midAngle) - iconSize / 2;

      final isSelected = selectedCategoryId == cat.id;
      final index = activeCategories.indexOf(cat);

      currentAngle += sweepAngle;

      return AnimatedBuilder(
        animation: gridAnimController,
        builder: (context, child) {
          final double start = (index / categories.length) * 0.5;
          final double end = (start + 0.4).clamp(0.0, 1.0);
          final curve = CurvedAnimation(
            parent: gridAnimController,
            curve: Interval(start, end, curve: Curves.easeOut),
          );
          final animValue = curve.value.clamp(0.0, 1.0);

          return Positioned(
            left: x,
            top: y,
            width: iconSize,
            height: iconSize + 20,
            child: Transform.scale(
              scale: animValue,
              child: Opacity(
                opacity: animValue,
                child: GestureDetector(
                  onTap: () => amount > 0
                      ? onCategorySelected(isSelected ? null : cat.id)
                      : null,
                  onLongPress: () => onCategoryLongPress(cat),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: iconSize,
                        width: iconSize,
                        decoration: BoxDecoration(
                          color: isSelected ? cat.color : cardColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: cat.color.withValues(
                                alpha: isSelected ? 0.4 : 0.0,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                            if (!isSelected)
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.3 : 0.08,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                          ],
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: isDark
                                      ? Colors.white12
                                      : Colors.grey.withValues(alpha: 0.15),
                                ),
                        ),
                        child: Icon(
                          cat.icon,
                          color: isSelected ? Colors.white : cat.color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cat.name,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}
