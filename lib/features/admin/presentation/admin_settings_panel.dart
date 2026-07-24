import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';

class AdminSettingsPanel extends StatefulWidget {
  const AdminSettingsPanel({super.key});

  @override
  State<AdminSettingsPanel> createState() => _AdminSettingsPanelState();
}

class _AdminSettingsPanelState extends State<AdminSettingsPanel> {
  final TextEditingController _proteinMultiplierController = TextEditingController(text: '1.8');
  final TextEditingController _calorieDeficitController = TextEditingController(text: '400');
  final TextEditingController _calorieSurplusController = TextEditingController(text: '350');

  bool _isSaved = false;

  @override
  void dispose() {
    _proteinMultiplierController.dispose();
    _calorieDeficitController.dispose();
    _calorieSurplusController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App-wide nutrition formula parameters saved!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Settings & Global Parameters',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            'Configure default fitness multipliers and system parameters for NutriLens.',
            style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
          ),
          const SizedBox(height: 24),

          Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Default Nutrition Formula Multipliers',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _proteinMultiplierController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Protein Multiplier (g per kg bodyweight)',
                    labelStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(LucideIcons.dumbbell, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _calorieDeficitController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Fat Loss Deficit (kcal)', labelStyle: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _calorieSurplusController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Muscle Gain Surplus (kcal)', labelStyle: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 24),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  icon: const Icon(LucideIcons.save, size: 18),
                  label: const Text('Save Parameters'),
                  onPressed: _saveSettings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
