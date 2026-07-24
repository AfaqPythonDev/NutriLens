import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class ConfidenceBadge extends StatelessWidget {
  final double confidence; // 0.0 to 1.0 or 0 to 100

  const ConfidenceBadge({
    super.key,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = confidence > 1.0 ? confidence : (confidence * 100);

    Color badgeColor;
    Color textColor;
    String labelText;

    if (normalized >= 85) {
      badgeColor = AppColors.emeraldTint;
      textColor = AppColors.emerald;
      labelText = '${normalized.toInt()}% Match';
    } else if (normalized >= 60) {
      badgeColor = AppColors.carbs.withOpacity(0.15);
      textColor = AppColors.carbs;
      labelText = '${normalized.toInt()}% Match';
    } else {
      badgeColor = AppColors.error.withOpacity(0.15);
      textColor = AppColors.error;
      labelText = '${normalized.toInt()}% Match';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: textColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            labelText,
            style: AppTypography.label(textColor).copyWith(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
