import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../models/user_profile.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/firebase/firestore_repository.dart';
import '../../../services/local/hive_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final AuthRepository _authRepo = AuthRepository();
  UserProfile _profile = UserProfile.defaultGuest();
  bool _isLoading = true;
  bool _geminiKeyConfigured = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final p = await _firestoreRepo.getProfile('guest');
    final hasKey = await Env.hasGeminiApiKey();
    if (mounted) {
      setState(() {
        _profile = p;
        _geminiKeyConfigured = hasKey;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateGoal(String newGoal) async {
    final updated = UserProfile.create(
      uid: _profile.uid,
      gender: _profile.gender,
      age: _profile.age,
      heightCm: _profile.heightCm,
      weightKg: _profile.weightKg,
      activityLevel: _profile.activityLevel,
      goal: newGoal,
      units: _profile.units,
      theme: _profile.theme,
    );

    await _firestoreRepo.saveProfile(updated);
    setState(() => _profile = updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitness goal & macro targets updated!')),
      );
    }
  }

  void _showApiKeyDialog() async {
    final currentKey = await Env.getGeminiApiKey();
    final controller = TextEditingController(text: currentKey);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(LucideIcons.key, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Gemini API Key', style: AppTypography.h3(AppColors.darkTextPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your Google Gemini API key to enable AI meal photo scanning and nutrition analysis.',
              style: AppTypography.body(AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: AppTypography.body(AppColors.darkTextPrimary),
              decoration: InputDecoration(
                hintText: 'Paste API Key (AIzaSy...)',
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Get a free API key at: aistudio.google.com',
              style: AppTypography.caption(AppColors.primary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final key = controller.text.trim();
              await Env.setGeminiApiKey(key);
              final hasKey = await Env.hasGeminiApiKey();
              if (mounted) {
                setState(() => _geminiKeyConfigured = hasKey);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(hasKey ? 'Gemini API key saved successfully!' : 'API key cleared.'),
                  ),
                );
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    await LocalStorageService().setGuestMode(false);
    await _authRepo.signOut();
    if (mounted) {
      context.go('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Header Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: AppColors.primarySoft,
                              child: const Icon(LucideIcons.user, size: 32, color: AppColors.primary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _authRepo.currentUser?.email ?? 'Guest User',
                                    style: AppTypography.bodyBold(textPrimary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_profile.weightKg.toInt()} kg • ${_profile.heightCm.toInt()} cm • ${_profile.age} yrs',
                                    style: AppTypography.caption(textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Daily Target Breakdown Card
                    Text('Daily Macro Targets', style: AppTypography.h2(textPrimary)),
                    const SizedBox(height: 12),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildTargetTile('Calories', '${_profile.calorieTarget} kcal', AppColors.calories),
                            _buildTargetTile('Protein', '${_profile.proteinTarget.toInt()}g', AppColors.protein),
                            _buildTargetTile('Carbs', '${_profile.carbTarget.toInt()}g', AppColors.carbs),
                            _buildTargetTile('Fat', '${_profile.fatTarget.toInt()}g', AppColors.fat),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Fitness Goal Selector
                    Text('Fitness Goal', style: AppTypography.h2(textPrimary)),
                    const SizedBox(height: 12),

                    _buildGoalOption('lose', 'Fat Loss (-400 kcal)', textPrimary),
                    _buildGoalOption('maintain', 'Maintain Weight', textPrimary),
                    _buildGoalOption('gain', 'Muscle Gain (+350 kcal)', textPrimary),

                    const SizedBox(height: 24),

                    // AI & API Configuration Card
                    Text('AI & Recognition Config', style: AppTypography.h2(textPrimary)),
                    const SizedBox(height: 12),

                    Card(
                      child: ListTile(
                        leading: const Icon(LucideIcons.key, color: AppColors.primary),
                        title: Text('Gemini Vision API Key', style: AppTypography.bodyBold(textPrimary)),
                        subtitle: Text(
                          _geminiKeyConfigured ? 'Configured & Active' : 'Not configured (Tap to enter key)',
                          style: AppTypography.caption(_geminiKeyConfigured ? AppColors.success : AppColors.error),
                        ),
                        trailing: const Icon(LucideIcons.chevronRight),
                        onTap: _showApiKeyDialog,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Account Actions
                    CustomButton(
                      text: _authRepo.isGuest ? 'Sign In / Register Account' : 'Sign Out',
                      icon: _authRepo.isGuest ? LucideIcons.logIn : LucideIcons.logOut,
                      variant: ButtonVariant.outline,
                      onPressed: _signOut,
                    ),
                    const SizedBox(height: 24),

                    Center(
                      child: Text(
                        'NutriLens v1.0.0 • Dark Mode Default',
                        style: AppTypography.caption(textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGoalOption(String key, String title, Color textPrimary) {
    final isSelected = _profile.goal == key;
    return Card(
      color: isSelected ? AppColors.primarySoft : null,
      child: ListTile(
        title: Text(title, style: AppTypography.bodyBold(textPrimary)),
        trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
        onTap: () => _updateGoal(key),
      ),
    );
  }

  Widget _buildTargetTile(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: AppTypography.caption(color)),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.bodyBold(color)),
      ],
    );
  }
}
