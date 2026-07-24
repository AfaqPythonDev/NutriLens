import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class MacroBar extends StatelessWidget {
  final String label;
  final double consumed;
  final double target;
  final Color color;

  const MacroBar({
    super.key,
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isOverTarget = target > 0 && consumed > target;
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    final barColor = isOverTarget ? AppColors.calories : color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.label(AppColors.textSecondary),
            ),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${consumed.toInt()}',
                    style: AppTypography.numberDisplay(
                      isOverTarget ? AppColors.calories : AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: '/${target.toInt()}g',
                    style: AppTypography.micro(AppColors.textTertiary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, val, child) {
                      return Container(
                        width: constraints.maxWidth * val,
                        height: 8,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: isOverTarget
                              ? [
                                  BoxShadow(
                                    color: AppColors.calories.withOpacity(0.4),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
