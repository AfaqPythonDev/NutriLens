import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';

class RejectedScreen extends StatelessWidget {
  final String reason;

  const RejectedScreen({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Friendly Rejection Illustration Container
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.utensilsCrossed,
                  size: 64,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 28),

              Text(
                'No Food Detected',
                style: AppTypography.h1(textPrimary),
              ),
              const SizedBox(height: 12),
              
              Text(
                reason,
                textAlign: TextAlign.center,
                style: AppTypography.body(textSecondary),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, size: 20, color: AppColors.warning),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'NutriLens analyzes food and beverages to calculate macros.',
                        style: AppTypography.caption(textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              CustomButton(
                text: 'Retake Photo',
                icon: LucideIcons.camera,
                onPressed: () => context.pushReplacement('/scan'),
                variant: ButtonVariant.primary,
              ),
              const SizedBox(height: 12),

              CustomButton(
                text: 'Search Manually',
                icon: LucideIcons.search,
                onPressed: () => context.pushReplacement('/search'),
                variant: ButtonVariant.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
