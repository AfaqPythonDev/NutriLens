import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/macro_ring.dart';
import '../../../models/meal_entry.dart';
import '../../../models/user_profile.dart';
import '../../../services/firebase/firestore_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  UserProfile _userProfile = UserProfile.defaultGuest();
  List<MealEntry> _todayMeals = [];
  bool _isLoading = true;
  final DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _firestoreRepo.getProfile('guest');
      final meals = await _firestoreRepo.getMealsForDate('guest', _selectedDate);

      if (mounted) {
        setState(() {
          _userProfile = profile;
          _todayMeals = meals;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get _consumedCalories => _todayMeals.fold(0, (sum, m) => sum + m.computed.calories.toInt());
  double get _consumedProtein => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.protein);
  double get _consumedCarbs => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.carbs);
  double get _consumedFat => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.fat);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final formattedDate = DateFormat('EEEE, MMM d').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('NutriLens', style: AppTypography.h2(AppColors.primary)),
            Text(formattedDate, style: AppTypography.caption(textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.user),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Calorie Ring & Macro Dashboard Card
                    MacroRingDashboard(
                      consumedCalories: _consumedCalories,
                      targetCalories: _userProfile.calorieTarget,
                      consumedProtein: _consumedProtein,
                      targetProtein: _userProfile.proteinTarget,
                      consumedCarbs: _consumedCarbs,
                      targetCarbs: _userProfile.carbTarget,
                      consumedFat: _consumedFat,
                      targetFat: _userProfile.fatTarget,
                    ),
                    const SizedBox(height: 28),

                    // Today's Meals Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Today's Logged Meals", style: AppTypography.h2(textPrimary)),
                        Text('${_todayMeals.length} items', style: AppTypography.caption(textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Meal List or Empty State
                    if (_todayMeals.isEmpty)
                      EmptyStateWidget(
                        icon: LucideIcons.camera,
                        title: 'No meals logged today',
                        description: 'Tap the Scan button below to photograph your meal and instantly track macros.',
                        buttonText: 'Scan Food Now',
                        onButtonPressed: () => context.push('/scan'),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _todayMeals.length,
                        itemBuilder: (context, index) {
                          final meal = _todayMeals[index];
                          return Card(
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
                                '${meal.type.displayName} • ${meal.computed.calories.toInt()} kcal (P: ${meal.computed.protein}g C: ${meal.computed.carbs}g F: ${meal.computed.fat}g)',
                                style: AppTypography.caption(textSecondary),
                              ),
                              trailing: IconButton(
                                icon: const Icon(LucideIcons.trash2, size: 18, color: AppColors.error),
                                onPressed: () async {
                                  await _firestoreRepo.deleteMeal(meal.userId, meal.id);
                                  _loadDashboardData();
                                },
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
