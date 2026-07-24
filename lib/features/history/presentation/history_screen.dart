import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../../../models/meal_entry.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/firebase/firestore_repository.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final AuthRepository _authRepo = AuthRepository();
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
    final userId = _authRepo.currentUserId;
    final fetched = await _firestoreRepo.getMealsForDate(userId, _selectedDate);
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
            textColor: AppColors.emerald,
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
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(_selectedDate);
    final totalCalories = _meals.fold(0, (sum, m) => sum + m.computed.calories.toInt());

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: const Text('Meal History'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Date Selector Navigation Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.surface1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.chevronLeft, color: AppColors.textPrimary),
                    onPressed: _selectPreviousDay,
                  ),
                  Column(
                    children: [
                      Text(dateStr, style: AppTypography.bodyBold(AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text('Total: $totalCalories kcal', style: AppTypography.caption(AppColors.emerald)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.chevronRight, color: AppColors.textPrimary),
                    onPressed: _selectNextDay,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.surface3),

            Expanded(
              child: _isLoading
                  ? ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: 4,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, __) => const SkeletonLoader(width: double.infinity, height: 72, borderRadius: 20),
                    )
                  : _meals.isEmpty
                      ? const EmptyStateWidget(
                          icon: LucideIcons.calendarX,
                          title: 'No meals on this date',
                          description: 'Use the arrows above to navigate dates or log meals via the Scan tab.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90), // §6.2 Safe bottom FAB padding fix
                          itemCount: _meals.length,
                          itemBuilder: (context, index) {
                            final meal = _meals[index];
                            return Dismissible(
                              key: Key(meal.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(LucideIcons.trash2, color: AppColors.error),
                              ),
                              onDismissed: (_) => _deleteMeal(meal),
                              child: AppCard(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.emeraldTint,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(LucideIcons.utensils, color: AppColors.emerald, size: 22),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            meal.food.name,
                                            style: AppTypography.bodyBold(AppColors.textPrimary),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${meal.type.displayName} • ${meal.computed.calories.toInt()} kcal',
                                            style: AppTypography.caption(AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'P: ${meal.computed.protein.toInt()}g',
                                      style: AppTypography.label(AppColors.emerald),
                                    ),
                                  ],
                                ),
                              ),
                            ).animate().fadeIn(duration: 200.ms, delay: (index * 30).ms);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
