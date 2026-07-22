import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../models/meal_entry.dart';
import '../../../services/firebase/firestore_repository.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  DateTime _selectedDate = DateTime.now();
  List<MealEntry> _meals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMeals();
  }

  Future<void> _fetchMeals() async {
    setState(() => _isLoading = true);
    final fetched = await _firestoreRepo.getMealsForDate('guest', _selectedDate);
    if (mounted) {
      setState(() {
        _meals = fetched;
        _isLoading = false;
      });
    }
  }

  void _selectPreviousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _fetchMeals();
  }

  void _selectNextDay() {
    setState(() {
      _selectedDate = _selectedDate.add(const Duration(days: 1));
    });
    _fetchMeals();
  }

  Future<void> _deleteMeal(MealEntry meal) async {
    await _firestoreRepo.deleteMeal(meal.userId, meal.id);
    _fetchMeals();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${meal.food.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await _firestoreRepo.saveMeal(meal);
              _fetchMeals();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(_selectedDate);
    final totalCalories = _meals.fold(0, (sum, m) => sum + m.computed.calories.toInt());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal History'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Date Selector Navigation Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.chevronLeft),
                    onPressed: _selectPreviousDay,
                  ),
                  Column(
                    children: [
                      Text(dateStr, style: AppTypography.bodyBold(textPrimary)),
                      Text('Total: $totalCalories kcal', style: AppTypography.caption(AppColors.primary)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.chevronRight),
                    onPressed: _selectNextDay,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Meals List / Empty State
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _meals.isEmpty
                      ? EmptyStateWidget(
                          icon: LucideIcons.calendarX,
                          title: 'No meals on this date',
                          description: 'Use the arrows above to navigate dates or log meals via the Scan tab.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _meals.length,
                          itemBuilder: (context, index) {
                            final meal = _meals[index];
                            return Dismissible(
                              key: Key(meal.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                color: AppColors.error,
                                child: const Icon(LucideIcons.trash2, color: Colors.white),
                              ),
                              onDismissed: (_) => _deleteMeal(meal),
                              child: Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(LucideIcons.utensils, color: AppColors.primary),
                                  ),
                                  title: Text(meal.food.name, style: AppTypography.bodyBold(textPrimary)),
                                  subtitle: Text(
                                    '${meal.type.displayName} • ${meal.computed.calories.toInt()} kcal',
                                    style: AppTypography.caption(textSecondary),
                                  ),
                                  trailing: Text(
                                    'P: ${meal.computed.protein}g',
                                    style: AppTypography.label(AppColors.primary),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
