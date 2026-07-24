import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/email_verification_banner.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/macro_ring.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../../../models/admin_models.dart';
import '../../../models/meal_entry.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/firebase/firestore_repository.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final AuthRepository _authRepo = AuthRepository();

  List<MealEntry> _todayMeals = [];
  List<AnnouncementModel> _announcements = [];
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
      final userId = _authRepo.currentUserId;
      final meals = await _firestoreRepo.getMealsForDate(userId, _selectedDate);
      final announcements = await _firestoreRepo.getActiveAnnouncements();

      if (mounted) {
        setState(() {
          _todayMeals = meals;
          _announcements = announcements;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMealWithUndo(MealEntry meal, int index) async {
    setState(() {
      _todayMeals.removeAt(index);
    });

    await _firestoreRepo.deleteMeal(meal.userId, meal.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.food.name} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.emerald,
          onPressed: () async {
            await _firestoreRepo.saveMeal(meal);
            _loadDashboardData();
          },
        ),
      ),
    );
  }

  int get _consumedCalories => _todayMeals.fold(0, (sum, m) => sum + m.computed.calories.toInt());
  double get _consumedProtein => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.protein);
  double get _consumedCarbs => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.carbs);
  double get _consumedFat => _todayMeals.fold(0.0, (sum, m) => sum + m.computed.fat);

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider);
    final formattedDate = DateFormat('EEEE, MMM d').format(_selectedDate);
    final isGuest = _authRepo.isGuest;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: Column(
          children: [
            Text('NutriLens', style: AppTypography.h2(AppColors.emerald)),
            Text(formattedDate, style: AppTypography.caption(AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.user, color: AppColors.textPrimary),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          const EmailVerificationBanner(),

          if (isGuest)
            Container(
              width: double.infinity,
              color: AppColors.surface2,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(LucideIcons.cloudOff, color: AppColors.textSecondary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Guest Mode — Local storage only.',
                      style: AppTypography.caption(AppColors.textSecondary),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/auth'),
                    child: Text('Sign In', style: AppTypography.label(AppColors.emerald)),
                  ),
                ],
              ),
            ),

          Expanded(
            child: _isLoading
                ? Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: const [
                        SkeletonLoader(width: double.infinity, height: 220, borderRadius: 20),
                        SizedBox(height: 24),
                        SkeletonLoader(width: double.infinity, height: 100, borderRadius: 20),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadDashboardData,
                    color: AppColors.emerald,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90), // §6.2 Bottom FAB safe padding fix
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_announcements.isNotEmpty) ...[
                            ..._announcements.map(
                              (a) => Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldTint,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.emerald.withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(LucideIcons.megaphone, color: AppColors.emerald, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(a.title, style: AppTypography.bodyBold(AppColors.textPrimary)),
                                          const SizedBox(height: 2),
                                          Text(a.body, style: AppTypography.caption(AppColors.textSecondary)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          // Hero Calorie Ring & Macro Dashboard Card
                          MacroRingDashboard(
                            consumedCalories: _consumedCalories,
                            targetCalories: userProfile.calorieTarget,
                            consumedProtein: _consumedProtein,
                            targetProtein: userProfile.proteinTarget,
                            consumedCarbs: _consumedCarbs,
                            targetCarbs: userProfile.carbTarget,
                            consumedFat: _consumedFat,
                            targetFat: userProfile.fatTarget,
                          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0),

                          SectionHeader(
                            title: "Today's Logged Meals",
                            trailing: Text('${_todayMeals.length} items', style: AppTypography.caption(AppColors.textSecondary)),
                          ),

                          if (_todayMeals.isEmpty)
                            EmptyStateWidget(
                              icon: LucideIcons.camera,
                              title: 'No meals logged today',
                              description: 'Tap the Scan button below to photograph your meal and instantly track macros.',
                              buttonText: 'Scan Food Now',
                              onButtonPressed: () => context.push('/scan'),
                            ).animate().fadeIn(duration: 400.ms)
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _todayMeals.length,
                              itemBuilder: (context, index) {
                                final meal = _todayMeals[index];
                                return Dismissible(
                                  key: Key(meal.id),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) => _deleteMealWithUndo(meal, index),
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(LucideIcons.trash2, color: AppColors.error),
                                  ),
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
                                              const SizedBox(height: 4),
                                              Text(
                                                'P: ${meal.computed.protein.toInt()}g • C: ${meal.computed.carbs.toInt()}g • F: ${meal.computed.fat.toInt()}g',
                                                style: AppTypography.micro(AppColors.textTertiary),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '${meal.computed.calories.toInt()} kcal',
                                          style: AppTypography.numberDisplay(AppColors.emerald, fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                ).animate().fadeIn(duration: 250.ms, delay: (index * 40).ms);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
