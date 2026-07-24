import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confidence_badge.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/macro_bar.dart';
import '../../../models/food_result.dart';
import '../../../models/meal_entry.dart';
import '../../../models/nutrition.dart';
import '../../../services/firebase/firestore_repository.dart';

class ResultScreen extends StatefulWidget {
  final FoodResult foodResult;

  const ResultScreen({super.key, required this.foodResult});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  late FoodResult _result;
  double _portionMultiplier = 1.0;
  double _portionGrams = 100.0;
  MealType _selectedMealType = MealType.lunch;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _result = widget.foodResult;
    _portionGrams = _result.nutrition.servingGrams > 0 ? _result.nutrition.servingGrams : 100.0;
  }

  void _updateGrams(double newGrams) {
    setState(() {
      _portionGrams = newGrams.clamp(10.0, 1000.0);
      final baseGrams = _result.nutrition.servingGrams > 0 ? _result.nutrition.servingGrams : 100.0;
      _portionMultiplier = _portionGrams / baseGrams;
    });
  }

  void _updateMultiplier(double multiplier) {
    setState(() {
      _portionMultiplier = multiplier;
      final baseGrams = _result.nutrition.servingGrams > 0 ? _result.nutrition.servingGrams : 100.0;
      _portionGrams = (baseGrams * multiplier).roundToDouble();
    });
  }

  void _openPortionSheet() {
    AppBottomSheet.show(
      context: context,
      title: 'Adjust Portion Size',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_portionGrams.toInt()}g',
                    style: AppTypography.display(AppColors.emerald, fontSize: 32),
                  ),
                  Text(
                    '(${_portionMultiplier.toStringAsFixed(2)}x serving)',
                    style: AppTypography.label(AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Slider(
                value: _portionGrams,
                min: 25.0,
                max: 800.0,
                divisions: 31,
                activeColor: AppColors.emerald,
                inactiveColor: AppColors.surface3,
                onChanged: (val) {
                  _updateGrams(val);
                  setSheetState(() {});
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [0.5, 1.0, 1.5, 2.0].map((m) {
                  final isSelected = (_portionMultiplier - m).abs() < 0.05;
                  return ChoiceChip(
                    label: Text('${m}x'),
                    selected: isSelected,
                    selectedColor: AppColors.emerald,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.textOnEmerald : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) {
                      _updateMultiplier(m);
                      setSheetState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Confirm Portion',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _logToDiary() async {
    setState(() => _isSaving = true);

    try {
      final mealEntry = MealEntry.create(
        userId: 'guest',
        type: _selectedMealType,
        food: _result,
        portionMultiplier: _portionMultiplier,
      );

      await _firestoreRepo.saveMeal(mealEntry);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(LucideIcons.checkCircle2, color: AppColors.emerald),
                SizedBox(width: 12),
                Text('Meal logged to diary! ✓'),
              ],
            ),
            backgroundColor: AppColors.surface2,
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to log meal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final computedNutrition = _result.nutrition.scaleByMultiplier(_portionMultiplier);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: const Text('Food Recognized'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search, color: AppColors.textPrimary),
            tooltip: 'Not correct? Search manually',
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card with Thumbnail & Title
              AppCard.elevated(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_result.imagePath != null && File(_result.imagePath!).existsSync())
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(_result.imagePath!),
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.emeraldTint,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(LucideIcons.utensils, size: 40, color: AppColors.emerald),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ConfidenceBadge(confidence: _result.confidence),
                              const SizedBox(width: 8),
                              Text(
                                _result.category,
                                style: AppTypography.caption(AppColors.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _result.name,
                            style: AppTypography.h1(AppColors.textPrimary),
                          ),
                          if (_result.notes != null && _result.notes!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              _result.notes!,
                              style: AppTypography.caption(AppColors.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().scale(begin: const Offset(0.96, 0.96), end: const Offset(1, 1), duration: 250.ms).fadeIn(duration: 250.ms),

              const SizedBox(height: 20),

              // Hero Calorie Display Card
              AppCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Calorie Content', style: AppTypography.label(AppColors.textSecondary)),
                        GestureDetector(
                          onTap: _openPortionSheet,
                          child: Row(
                            children: [
                              Text('${_portionGrams.toInt()}g', style: AppTypography.label(AppColors.emerald)),
                              const SizedBox(width: 4),
                              const Icon(LucideIcons.edit2, size: 14, color: AppColors.emerald),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${computedNutrition.calories.toInt()} kcal',
                      style: AppTypography.display(AppColors.calories, fontSize: 44),
                    ),
                    const SizedBox(height: 20),

                    // Macro Bars
                    MacroBar(
                      label: 'Protein',
                      consumed: computedNutrition.protein,
                      target: 50,
                      color: AppColors.protein,
                    ),
                    const SizedBox(height: 12),
                    MacroBar(
                      label: 'Carbs',
                      consumed: computedNutrition.carbs,
                      target: 100,
                      color: AppColors.carbs,
                    ),
                    const SizedBox(height: 12),
                    MacroBar(
                      label: 'Fat',
                      consumed: computedNutrition.fat,
                      target: 30,
                      color: AppColors.fat,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms, delay: 100.ms),

              const SizedBox(height: 24),

              // Segmented Meal Type Selector
              Text('Meal Category', style: AppTypography.h2(AppColors.textPrimary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: MealType.values.map((type) {
                  final isSelected = _selectedMealType == type;
                  return ChoiceChip(
                    label: Text(type.displayName),
                    selected: isSelected,
                    selectedColor: AppColors.emerald,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.textOnEmerald : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedMealType = type);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                text: 'Add to Daily Diary',
                icon: LucideIcons.plus,
                isLoading: _isSaving,
                showGlow: true,
                onPressed: _logToDiary,
              ),

              const SizedBox(height: 12),

              Center(
                child: GhostButton(
                  text: 'Not correct? Search USDA Database',
                  onPressed: () => context.push('/search'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
