import 'package:flutter/material.dart';
import '../theme/colors.dart';

enum CardVariant { standard, elevated }

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final CardVariant variant;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20.0),
    this.margin,
    this.variant = CardVariant.standard,
    this.onTap,
  });

  const AppCard.elevated({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20.0),
    this.margin,
    this.onTap,
  }) : variant = CardVariant.elevated;

  @override
  Widget build(BuildContext context) {
    final bgColor = variant == CardVariant.elevated ? AppColors.surface2 : AppColors.surface1;
    final shadows = variant == CardVariant.elevated ? AppColors.shadowMd : AppColors.shadowSm;

    final cardChild = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: shadows,
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: cardChild,
      );
    }

    return cardChild;
  }
}
