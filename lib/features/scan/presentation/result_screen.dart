import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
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

  Future<void> _logToDiary() async {
    setState(() => _isSaving = true);

    try {
      final mealEntry = MealEntry.create(
        userId: 'guest', // Handled via FirestoreRepo auth context
        type: _selectedMealType,
        food: _result,
        portionMultiplier: _portionMultiplier,
      );

      await _firestoreRepo.saveMeal(mealEntry);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(LucideIcons.checkCircle2, color: AppColors.primary),
                SizedBox(width: 12),
                Text('Meal logged successfully!'),
              ],
            ),
            backgroundColor: AppColors.darkSurface,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final computedNutrition = _result.nutrition.scaleByMultiplier(_portionMultiplier);
    final confidencePct = (_result.confidence * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Identification Result'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search),
            tooltip: 'Not correct? Search manually',
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card with Thumbnail & Title
              Row(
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
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(LucideIcons.utensils, size: 40, color: AppColors.primary),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$confidencePct% Match',
                                style: AppTypography.caption(AppColors.primary),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _result.category,
                              style: AppTypography.caption(textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _result.name,
                          style: AppTypography.h1(textPrimary),
                        ),
                        if (_result.notes != null && _result.notes!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _result.notes!,
                            style: AppTypography.caption(textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Macro Summary Grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMacroTile(
                      label: 'Calories',
                      value: '${computedNutrition.calories.toInt()}',
                      unit: 'kcal',
                      color: AppColors.calories,
                    ),
                    _buildMacroTile(
                      label: 'Protein',
                      value: '${computedNutrition.protein}g',
                      unit: 'P',
                      color: AppColors.protein,
                    ),
                    _buildMacroTile(
                      label: 'Carbs',
                      value: '${computedNutrition.carbs}g',
                      unit: 'C',
                      color: AppColors.carbs,
                    ),
                    _buildMacroTile(
                      label: 'Fat',
                      value: '${computedNutrition.fat}g',
                      unit: 'F',
                      color: AppColors.fat,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Portion Adjuster Slider & Quick Chips
              Text('Adjust Portion Size', style: AppTypography.h2(textPrimary)),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Portion: ${_portionGrams.toInt()}g',
                    style: AppTypography.bodyBold(AppColors.primary),
                  ),
                  Text(
                    '(${_portionMultiplier.toStringAsFixed(2)}x serving)',
                    style: AppTypography.caption(textSecondary),
                  ),
                ],
              ),
              Slider(
                value: _portionGrams,
                min: 25.0,
                max: 800.0,
                divisions: 31,
                activeColor: AppColors.primary,
                onChanged: _updateGrams,
              ),

              // Portion Multiplier Quick Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [0.5, 1.0, 1.5, 2.0].map((m) {
                  final isSelected = (_portionMultiplier - m).abs() < 0.05;
                  return ChoiceChip(
                    label: Text('${m}x'),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => _updateMultiplier(m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Meal Type Selector
              Text('Meal Type', style: AppTypography.h2(textPrimary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: MealType.values.map((type) {
                  final isSelected = _selectedMealType == type;
                  return ChoiceChip(
                    label: Text(type.displayName),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (val) {
                      if (val) setState(() => _selectedMealType = type);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // Add to Diary Action Button
              CustomButton(
                text: 'Add to Daily Diary',
                icon: LucideIcons.plus,
                isLoading: _isSaving,
                onPressed: _logToDiary,
              ),
              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: () => context.push('/search'),
                  child: Text(
                    'Not correct? Search USDA Database',
                    style: AppTypography.label(textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMacroTile({
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Column(
      children: [
        Text(label, style: AppTypography.caption(color)),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.numberDisplay(color, fontSize: 18)),
      ],
    );
  }
}
