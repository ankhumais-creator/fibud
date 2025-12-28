import 'package:flutter/material.dart';

/// Reusable icon button widget with consistent styling
class IconButtonWidget extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;
  final double iconSize;
  final double padding;
  final double borderRadius;
  final String? tooltip;
  final String? semanticLabel;

  const IconButtonWidget({
    super.key,
    required this.icon,
    required this.onTap,
    required this.isDark,
    this.iconSize = 22,
    this.padding = 10,
    this.borderRadius = 12,
    this.tooltip,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final Widget button = Semantics(
      label: semanticLabel ?? tooltip,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            size: iconSize,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }
    return button;
  }
}
