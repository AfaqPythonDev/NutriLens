import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../models/user_profile.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/local/hive_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final AuthRepository _authRepo = AuthRepository();
  bool _isEditing = false;
  bool _geminiKeyConfigured = false;
  bool _isSaving = false;
  bool _isDeleting = false;

  // Form Controllers
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  // Form Selections
  late String _gender;
  late String _activityLevel;
  late String _goal;

  // Unit Toggles
  bool _useImperialWeight = false;
  bool _useImperialHeight = false;

  // Form Validation Errors
  String? _nameError;
  String? _ageError;
  String? _heightError;
  String? _weightError;

  @override
  void initState() {
    super.initState();
    _initControllers();
    _checkGeminiKey();
  }

  void _initControllers() {
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile.name);
    _ageController = TextEditingController(text: profile.age.toString());
    _heightController = TextEditingController(text: profile.heightCm.toInt().toString());
    _weightController = TextEditingController(text: profile.weightKg.toInt().toString());

    _gender = profile.gender;
    _activityLevel = profile.activityLevel;
    _goal = profile.goal;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _checkGeminiKey() async {
    final hasKey = await Env.hasGeminiApiKey();
    if (mounted) {
      setState(() => _geminiKeyConfigured = hasKey);
    }
  }

  void _populateFormFromProfile(UserProfile profile) {
    _nameController.text = profile.name;
    _ageController.text = profile.age.toString();

    if (_useImperialHeight) {
      final inchesTotal = profile.heightCm / 2.54;
      _heightController.text = (inchesTotal / 12).toStringAsFixed(1);
    } else {
      _heightController.text = profile.heightCm.round().toString();
    }

    if (_useImperialWeight) {
      _weightController.text = (profile.weightKg * 2.20462).round().toString();
    } else {
      _weightController.text = profile.weightKg.round().toString();
    }

    _gender = profile.gender;
    _activityLevel = profile.activityLevel;
    _goal = profile.goal;
    _clearErrors();
  }

  void _clearErrors() {
    _nameError = null;
    _ageError = null;
    _heightError = null;
    _weightError = null;
  }

  bool _validateForm() {
    bool isValid = true;
    _clearErrors();

    if (_nameController.text.trim().isEmpty) {
      _nameError = 'Name cannot be empty';
      isValid = false;
    }

    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age < 13 || age > 100) {
      _ageError = 'Age must be between 13 and 100 years';
      isValid = false;
    }

    final heightVal = double.tryParse(_heightController.text.trim());
    if (heightVal == null) {
      _heightError = 'Enter a valid height';
      isValid = false;
    } else {
      final cmVal = _useImperialHeight ? (heightVal * 30.48) : heightVal;
      if (cmVal < 100 || cmVal > 250) {
        _heightError = _useImperialHeight
            ? 'Height must be 3.3 ft to 8.2 ft'
            : 'Height must be between 100 and 250 cm';
        isValid = false;
      }
    }

    final weightVal = double.tryParse(_weightController.text.trim());
    if (weightVal == null) {
      _weightError = 'Enter a valid weight';
      isValid = false;
    } else {
      final kgVal = _useImperialWeight ? (weightVal / 2.20462) : weightVal;
      if (kgVal < 30 || kgVal > 300) {
        _weightError = _useImperialWeight
            ? 'Weight must be 66 lbs to 660 lbs'
            : 'Weight must be between 30 and 300 kg';
        isValid = false;
      }
    }

    setState(() {});
    return isValid;
  }

  Future<void> _saveProfile() async {
    if (!_validateForm()) return;

    setState(() => _isSaving = true);

    try {
      final rawHeight = double.parse(_heightController.text.trim());
      final rawWeight = double.parse(_weightController.text.trim());

      final double heightCm = _useImperialHeight ? (rawHeight * 30.48) : rawHeight;
      final double weightKg = _useImperialWeight ? (rawWeight / 2.20462) : rawWeight;
      final int age = int.parse(_ageController.text.trim());

      await ref.read(userProfileProvider.notifier).updateProfile(
            name: _nameController.text.trim(),
            gender: _gender,
            age: age,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: _activityLevel,
            goal: _goal,
            units: _useImperialWeight ? 'imperial' : 'metric',
          );

      if (mounted) {
        setState(() {
          _isEditing = false;
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile & daily macro targets updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save profile: ${e.toString()}')),
        );
      }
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

  Future<void> _confirmDeleteAccount() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(LucideIcons.trash2, color: AppColors.error),
            SizedBox(width: 10),
            Text('Delete Account?'),
          ],
        ),
        content: const Text(
          'This action is irreversible. All your Firestore user data, custom profile settings, and account credentials will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isDeleting = true);
              try {
                await _authRepo.deleteAccount();
                await LocalStorageService().setGuestMode(false);
                if (mounted) {
                  context.go('/auth');
                }
              } catch (e) {
                if (mounted) {
                  setState(() => _isDeleting = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString().replaceAll('AuthFailure: ', ''))),
                  );
                }
              }
            },
            child: const Text('Permanently Delete'),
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
    final profile = ref.watch(userProfileProvider);
    final user = _authRepo.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(LucideIcons.pencil, color: AppColors.primary),
              onPressed: () {
                _populateFormFromProfile(profile);
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                              profile.name,
                              style: AppTypography.h2(textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? 'Guest Mode',
                              style: AppTypography.caption(textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  user?.emailVerified == true ? LucideIcons.checkCircle : LucideIcons.helpCircle,
                                  size: 14,
                                  color: user?.emailVerified == true ? AppColors.success : Colors.amber,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user == null
                                      ? 'Local Guest'
                                      : user.emailVerified
                                          ? 'Verified Account'
                                          : 'Email Unverified',
                                  style: AppTypography.caption(
                                    user?.emailVerified == true ? AppColors.success : Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_isEditing) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Edit Personal Stats', style: AppTypography.h2(textPrimary)),
                    TextButton.icon(
                      icon: const Icon(LucideIcons.x, size: 18),
                      label: const Text('Cancel'),
                      onPressed: () => setState(() => _isEditing = false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _nameController,
                          style: AppTypography.body(textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(LucideIcons.user),
                            errorText: _nameError,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text('Gender', style: AppTypography.bodyBold(textPrimary)),
                        const SizedBox(height: 8),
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
                        const SizedBox(height: 16),

                        TextField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          style: AppTypography.body(textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Age (years)',
                            prefixIcon: const Icon(LucideIcons.calendar),
                            errorText: _ageError,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _heightController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: AppTypography.body(textPrimary),
                                decoration: InputDecoration(
                                  labelText: _useImperialHeight ? 'Height (feet)' : 'Height (cm)',
                                  prefixIcon: const Icon(LucideIcons.ruler),
                                  errorText: _heightError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ToggleButtons(
                              isSelected: [!_useImperialHeight, _useImperialHeight],
                              borderRadius: BorderRadius.circular(10),
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                              onPressed: (index) {
                                final isImp = index == 1;
                                if (isImp != _useImperialHeight) {
                                  final val = double.tryParse(_heightController.text.trim()) ?? 175.0;
                                  setState(() {
                                    _useImperialHeight = isImp;
                                    if (isImp) {
                                      _heightController.text = (val / 30.48).toStringAsFixed(1);
                                    } else {
                                      _heightController.text = (val * 30.48).round().toString();
                                    }
                                  });
                                }
                              },
                              children: const [Text('cm'), Text('ft')],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _weightController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: AppTypography.body(textPrimary),
                                decoration: InputDecoration(
                                  labelText: _useImperialWeight ? 'Weight (lbs)' : 'Weight (kg)',
                                  prefixIcon: const Icon(LucideIcons.scale),
                                  errorText: _weightError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ToggleButtons(
                              isSelected: [!_useImperialWeight, _useImperialWeight],
                              borderRadius: BorderRadius.circular(10),
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                              onPressed: (index) {
                                final isImp = index == 1;
                                if (isImp != _useImperialWeight) {
                                  final val = double.tryParse(_weightController.text.trim()) ?? 75.0;
                                  setState(() {
                                    _useImperialWeight = isImp;
                                    if (isImp) {
                                      _weightController.text = (val * 2.20462).round().toString();
                                    } else {
                                      _weightController.text = (val / 2.20462).round().toString();
                                    }
                                  });
                                }
                              },
                              children: const [Text('kg'), Text('lbs')],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Text('Activity Level', style: AppTypography.bodyBold(textPrimary)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _activityLevel,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: const Icon(LucideIcons.activity),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'sedentary', child: Text('Sedentary (Little exercise)')),
                            DropdownMenuItem(value: 'light', child: Text('Light (1-3 days/wk)')),
                            DropdownMenuItem(value: 'moderate', child: Text('Moderate (3-5 days/wk)')),
                            DropdownMenuItem(value: 'active', child: Text('Active (6-7 days/wk)')),
                            DropdownMenuItem(value: 'extra', child: Text('Very Active (Heavy training)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _activityLevel = val);
                          },
                        ),
                        const SizedBox(height: 20),

                        Text('Fitness Goal', style: AppTypography.bodyBold(textPrimary)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _goal,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            prefixIcon: const Icon(LucideIcons.target),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'lose', child: Text('Fat Loss (-400 kcal)')),
                            DropdownMenuItem(value: 'maintain', child: Text('Maintain Weight')),
                            DropdownMenuItem(value: 'gain', child: Text('Muscle Gain (+350 kcal)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _goal = val);
                          },
                        ),
                        const SizedBox(height: 24),

                        CustomButton(
                          text: 'Save & Recalculate Targets',
                          icon: LucideIcons.save,
                          isLoading: _isSaving,
                          onPressed: _saveProfile,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Daily Macro Targets', style: AppTypography.h2(textPrimary)),
                    TextButton.icon(
                      icon: const Icon(LucideIcons.edit2, size: 16),
                      label: const Text('Edit Stats'),
                      onPressed: () {
                        _populateFormFromProfile(profile);
                        setState(() => _isEditing = true);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTargetTile('Calories', '${profile.calorieTarget} kcal', AppColors.calories),
                        _buildTargetTile('Protein', '${profile.proteinTarget.toInt()}g', AppColors.protein),
                        _buildTargetTile('Carbs', '${profile.carbTarget.toInt()}g', AppColors.carbs),
                        _buildTargetTile('Fat', '${profile.fatTarget.toInt()}g', AppColors.fat),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text('Primary Fitness Goal', style: AppTypography.h2(textPrimary)),
                const SizedBox(height: 12),

                _buildGoalOption('lose', 'Fat Loss (-400 kcal)', profile, textPrimary),
                _buildGoalOption('maintain', 'Maintain Weight', profile, textPrimary),
                _buildGoalOption('gain', 'Muscle Gain (+350 kcal)', profile, textPrimary),

                const SizedBox(height: 24),
              ],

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

              CustomButton(
                text: _authRepo.isGuest ? 'Sign In / Register Account' : 'Sign Out',
                icon: _authRepo.isGuest ? LucideIcons.logIn : LucideIcons.logOut,
                variant: ButtonVariant.outline,
                onPressed: _signOut,
              ),
              const SizedBox(height: 16),

              if (!_authRepo.isGuest)
                CustomButton(
                  text: 'Delete Account',
                  icon: LucideIcons.trash2,
                  variant: ButtonVariant.outline,
                  isLoading: _isDeleting,
                  onPressed: _confirmDeleteAccount,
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

  Widget _buildGoalOption(String key, String title, UserProfile profile, Color textPrimary) {
    final isSelected = profile.goal == key;
    return Card(
      color: isSelected ? AppColors.primarySoft : null,
      child: ListTile(
        title: Text(title, style: AppTypography.bodyBold(textPrimary)),
        trailing: isSelected ? const Icon(LucideIcons.check, color: AppColors.primary) : null,
        onTap: () async {
          await ref.read(userProfileProvider.notifier).updateProfile(
                name: profile.name,
                gender: profile.gender,
                age: profile.age,
                heightCm: profile.heightCm,
                weightKg: profile.weightKg,
                activityLevel: profile.activityLevel,
                goal: key,
                units: profile.units,
              );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitness goal & macro targets updated!')),
            );
          }
        },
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
