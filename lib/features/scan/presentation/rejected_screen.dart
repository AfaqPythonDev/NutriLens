import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Coral-tinted icon in a circle
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.calories.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.calories.withValues(alpha: 0.3)),
                ),
                child: const Icon(
                  LucideIcons.utensilsCrossed,
                  size: 64,
                  color: AppColors.calories,
                ),
              ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 28),

              Text(
                "That Doesn't Look Like Food",
                style: AppTypography.h1(AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              Text(
                reason,
                textAlign: TextAlign.center,
                style: AppTypography.body(AppColors.textSecondary),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, size: 20, color: AppColors.carbs),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'NutriLens analyzes food and beverages to accurately estimate nutritional macros.',
                        style: AppTypography.caption(AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              PrimaryButton(
                text: 'Try Again',
                icon: LucideIcons.camera,
                onPressed: () => context.pushReplacement('/scan'),
              ),
              const SizedBox(height: 12),

              SecondaryButton(
                text: 'Search Manually',
                icon: LucideIcons.search,
                onPressed: () => context.pushReplacement('/search'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
