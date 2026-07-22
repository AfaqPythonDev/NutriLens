import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class MacroRingDashboard extends StatelessWidget {
  final int consumedCalories;
  final int targetCalories;
  final double consumedProtein;
  final double targetProtein;
  final double consumedCarbs;
  final double targetCarbs;
  final double consumedFat;
  final double targetFat;

  const MacroRingDashboard({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
    required this.consumedProtein,
    required this.targetProtein,
    required this.consumedCarbs,
    required this.targetCarbs,
    required this.consumedFat,
    required this.targetFat,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final remainingCalories = (targetCalories - consumedCalories).clamp(0, 9999);
    final calorieProgress = targetCalories > 0
        ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Circular Donut Progress Chart
              SizedBox(
                height: 120,
                width: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 42,
                        startDegreeOffset: 270,
                        sections: [
                          PieChartSectionData(
                            color: AppColors.primary,
                            value: calorieProgress,
                            radius: 12,
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
                            value: 1.0 - calorieProgress,
                            radius: 12,
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$consumedCalories',
                          style: AppTypography.numberDisplay(textPrimary, fontSize: 22),
                        ),
                        Text(
                          '/ $targetCalories',
                          style: AppTypography.caption(textSecondary),
                        ),
                        Text(
                          'kcal',
                          style: AppTypography.caption(AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Remaining Calorie Summary
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remaining Today',
                      style: AppTypography.label(textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$remainingCalories kcal',
                      style: AppTypography.numberDisplay(AppColors.primary, fontSize: 24),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.bolt, size: 16, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Goal: $targetCalories kcal',
                          style: AppTypography.caption(textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 20),
          // Macro Progress Bars Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _buildMacroBar(
                  context,
                  label: 'Protein',
                  consumed: consumedProtein,
                  target: targetProtein,
                  color: AppColors.protein,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMacroBar(
                  context,
                  label: 'Carbs',
                  consumed: consumedCarbs,
                  target: targetCarbs,
                  color: AppColors.carbs,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMacroBar(
                  context,
                  label: 'Fat',
                  consumed: consumedFat,
                  target: targetFat,
                  color: AppColors.fat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBar(
    BuildContext context, {
    required String label,
    required double consumed,
    required double target,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.caption(textSecondary)),
            Text('${consumed.toInt()}/${target.toInt()}g', style: AppTypography.caption(textPrimary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
