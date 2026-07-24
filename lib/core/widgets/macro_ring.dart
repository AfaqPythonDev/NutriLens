import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import 'app_card.dart';
import 'macro_bar.dart';

class MacroRingDashboard extends StatefulWidget {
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
  State<MacroRingDashboard> createState() => _MacroRingDashboardState();
}

class _MacroRingDashboardState extends State<MacroRingDashboard> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant MacroRingDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consumedCalories != widget.consumedCalories ||
        oldWidget.targetCalories != widget.targetCalories) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    final targetProgress = widget.targetCalories > 0
        ? (widget.consumedCalories / widget.targetCalories).clamp(0.0, 1.0)
        : 0.0;
    _progressAnim = Tween<double>(begin: 0.0, end: targetProgress).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isOverGoal = widget.consumedCalories > widget.targetCalories;
    final remainingCalories = (widget.targetCalories - widget.consumedCalories);
    final overCalories = widget.consumedCalories - widget.targetCalories;

    return AppCard.elevated(
      child: Column(
        children: [
          Row(
            children: [
              // Hero Calorie Ring Custom Painter
              SizedBox(
                width: 140,
                height: 140,
                child: AnimatedBuilder(
                  animation: _progressAnim,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _CalorieRingPainter(
                        progress: _progressAnim.value,
                        isOverGoal: isOverGoal,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isOverGoal ? '+$overCalories' : '${remainingCalories.clamp(0, 9999)}',
                              style: AppTypography.display(
                                isOverGoal ? AppColors.calories : AppColors.textPrimary,
                                fontSize: 30,
                              ),
                            ),
                            Text(
                              isOverGoal ? 'over goal' : 'kcal left',
                              style: AppTypography.caption(
                                isOverGoal ? AppColors.calories : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 20),
              // Remaining Today Summary
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Calorie Budget',
                      style: AppTypography.label(AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.consumedCalories} / ${widget.targetCalories} kcal',
                      style: AppTypography.numberDisplay(
                        isOverGoal ? AppColors.calories : AppColors.emerald,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isOverGoal
                            ? AppColors.calories.withOpacity(0.12)
                            : AppColors.emeraldTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isOverGoal ? Icons.warning_amber_rounded : Icons.bolt,
                            size: 14,
                            color: isOverGoal ? AppColors.calories : AppColors.emerald,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOverGoal ? 'Over Budget' : 'Goal: ${widget.targetCalories} kcal',
                            style: AppTypography.caption(
                              isOverGoal ? AppColors.calories : AppColors.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.surface3, height: 1),
          const SizedBox(height: 20),
          // Macro Bars
          Row(
            children: [
              Expanded(
                child: MacroBar(
                  label: 'Protein',
                  consumed: widget.consumedProtein,
                  target: widget.targetProtein,
                  color: AppColors.protein,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MacroBar(
                  label: 'Carbs',
                  consumed: widget.consumedCarbs,
                  target: widget.targetTargetCarbsOrDefault(widget.targetCarbs),
                  color: AppColors.carbs,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MacroBar(
                  label: 'Fat',
                  consumed: widget.consumedFat,
                  target: widget.targetFat,
                  color: AppColors.fat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

extension on MacroRingDashboard {
  double targetTargetCarbsOrDefault(double val) => val <= 0 ? 250.0 : val;
}

class _CalorieRingPainter extends CustomPainter {
  final double progress;
  final bool isOverGoal;

  _CalorieRingPainter({required this.progress, required this.isOverGoal});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 16) / 2;
    const strokeWidth = 12.0;

    // Background track
    final trackPaint = Paint()
      ..color = AppColors.surface3
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * pi * progress;

    if (isOverGoal) {
      final overPaint = Paint()
        ..color = AppColors.calories
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi,
        false,
        overPaint,
      );
    } else {
      final rect = Rect.fromCircle(center: center, radius: radius);

      // Sweep Gradient arc
      final gradient = SweepGradient(
        startAngle: -pi / 2,
        endAngle: -pi / 2 + sweepAngle,
        colors: const [AppColors.emerald, AppColors.emeraldBright],
      );

      final progressPaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isOverGoal != isOverGoal;
  }
}
