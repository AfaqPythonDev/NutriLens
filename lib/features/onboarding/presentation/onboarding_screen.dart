import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../models/user_profile.dart';
import '../../../services/firebase/firestore_repository.dart';
import '../../../services/local/hive_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final LocalStorageService _localStore = LocalStorageService();

  int _currentStep = 0;

  // Form State
  String _gender = 'male';
  int _age = 24;
  double _heightCm = 178.0;
  double _weightKg = 74.0;
  String _activityLevel = 'moderate';
  String _goal = 'maintain';

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final profile = UserProfile.create(
      uid: 'guest',
      gender: _gender,
      age: _age,
      heightCm: _heightCm,
      weightKg: _weightKg,
      activityLevel: _activityLevel,
      goal: _goal,
    );

    await _firestoreRepo.saveProfile(profile);
    await _localStore.setOnboarded(true);

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Top Progress Indicator
              Row(
                children: List.generate(
                  4,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index <= _currentStep ? AppColors.primary : AppColors.darkBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentStep = page),
                  children: [
                    _buildStepWelcome(textPrimary),
                    _buildStepMetrics(textPrimary),
                    _buildStepActivity(textPrimary),
                    _buildStepGoal(textPrimary),
                  ],
                ),
              ),

              CustomButton(
                text: _currentStep == 3 ? 'Calculate Targets & Start' : 'Continue',
                icon: LucideIcons.arrowRight,
                onPressed: _nextStep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepWelcome(Color textPrimary) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(LucideIcons.camera, size: 64, color: AppColors.primary),
        ),
        const SizedBox(height: 32),
        Text(
          'Welcome to NutriLens',
          style: AppTypography.display(textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Know what you eat, before you eat it. Track calories and protein instantly with AI vision.',
          style: AppTypography.body(AppColors.darkTextSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepMetrics(Color textPrimary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About You', style: AppTypography.h1(textPrimary)),
        const SizedBox(height: 8),
        Text('We use Mifflin-St Jeor formulas to personalize your targets.', style: AppTypography.caption(AppColors.darkTextSecondary)),
        const SizedBox(height: 32),

        // Gender Selector
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Male')),
                selected: _gender == 'male',
                selectedColor: AppColors.primary,
                onSelected: (val) => setState(() => _gender = 'male'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Female')),
                selected: _gender == 'female',
                selectedColor: AppColors.primary,
                onSelected: (val) => setState(() => _gender = 'female'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        Text('Age: $_age years', style: AppTypography.bodyBold(textPrimary)),
        Slider(
          value: _age.toDouble(),
          min: 15,
          max: 80,
          divisions: 65,
          onChanged: (val) => setState(() => _age = val.toInt()),
        ),

        Text('Height: ${_heightCm.toInt()} cm', style: AppTypography.bodyBold(textPrimary)),
        Slider(
          value: _heightCm,
          min: 130,
          max: 220,
          divisions: 90,
          onChanged: (val) => setState(() => _heightCm = val),
        ),

        Text('Weight: ${_weightKg.toInt()} kg', style: AppTypography.bodyBold(textPrimary)),
        Slider(
          value: _weightKg,
          min: 40,
          max: 160,
          divisions: 120,
          onChanged: (val) => setState(() => _weightKg = val),
        ),
      ],
    );
  }

  Widget _buildStepActivity(Color textPrimary) {
    final activities = [
      {'key': 'sedentary', 'title': 'Sedentary', 'desc': 'Office work, little exercise'},
      {'key': 'light', 'title': 'Light Activity', 'desc': 'Exercise 1-3 days/week'},
      {'key': 'moderate', 'title': 'Moderate Activity', 'desc': 'Exercise 3-5 days/week'},
      {'key': 'active', 'title': 'Very Active', 'desc': 'Heavy training 6-7 days/week'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Activity Level', style: AppTypography.h1(textPrimary)),
        const SizedBox(height: 24),
        ...activities.map((a) {
          final isSelected = _activityLevel == a['key'];
          return Card(
            color: isSelected ? AppColors.primarySoft : null,
            child: ListTile(
              title: Text(a['title']!, style: AppTypography.bodyBold(textPrimary)),
              subtitle: Text(a['desc']!, style: AppTypography.caption(AppColors.darkTextSecondary)),
              trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
              onTap: () => setState(() => _activityLevel = a['key']!),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStepGoal(Color textPrimary) {
    final goals = [
      {'key': 'lose', 'title': 'Fat Loss (-400 kcal)', 'desc': 'Deficit for steady fat loss'},
      {'key': 'maintain', 'title': 'Maintain Weight', 'desc': 'Maintain current weight & energy'},
      {'key': 'gain', 'title': 'Muscle Gain (+350 kcal)', 'desc': 'Surplus for lean hypertrophy'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Primary Fitness Goal', style: AppTypography.h1(textPrimary)),
        const SizedBox(height: 24),
        ...goals.map((g) {
          final isSelected = _goal == g['key'];
          return Card(
            color: isSelected ? AppColors.primarySoft : null,
            child: ListTile(
              title: Text(g['title']!, style: AppTypography.bodyBold(textPrimary)),
              subtitle: Text(g['desc']!, style: AppTypography.caption(AppColors.darkTextSecondary)),
              trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
              onTap: () => setState(() => _goal = g['key']!),
            ),
          );
        }),
      ],
    );
  }
}
