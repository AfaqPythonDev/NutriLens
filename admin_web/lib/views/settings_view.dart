import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();

  final TextEditingController _deficitCtrl = TextEditingController(text: '400');
  final TextEditingController _surplusCtrl = TextEditingController(text: '350');
  final TextEditingController _defaultCalCtrl = TextEditingController(text: '2200');
  bool _maintenanceMode = false;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final settings = await _firestoreService.getAdminSettings();
      if (mounted) {
        setState(() {
          _deficitCtrl.text = (settings['fatLossDeficit'] ?? 400).toString();
          _surplusCtrl.text = (settings['muscleGainSurplus'] ?? 350).toString();
          _defaultCalCtrl.text = (settings['defaultCalorieTarget'] ?? 2200).toString();
          _maintenanceMode = settings['systemMaintenance'] ?? false;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      await _firestoreService.saveAdminSettings({
        'fatLossDeficit': int.tryParse(_deficitCtrl.text) ?? 400,
        'muscleGainSurplus': int.tryParse(_surplusCtrl.text) ?? 350,
        'defaultCalorieTarget': int.tryParse(_defaultCalCtrl.text) ?? 2200,
        'systemMaintenance': _maintenanceMode,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Global system settings updated successfully!'), backgroundColor: AdminTheme.emerald),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save settings: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _deficitCtrl.dispose();
    _surplusCtrl.dispose();
    _defaultCalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AdminTheme.emerald)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Admin System Settings', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text('Configure global target calculation multipliers and system status flags', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),

          Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Global Nutrition Multipliers', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _deficitCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Fat Loss Calorie Deficit (kcal)',
                        prefixIcon: Icon(LucideIcons.trendingDown, color: AdminTheme.warning),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _surplusCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Muscle Gain Calorie Surplus (kcal)',
                        prefixIcon: Icon(LucideIcons.trendingUp, color: AdminTheme.emerald),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _defaultCalCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default Fallback Daily Calorie Goal (kcal)',
                        prefixIcon: Icon(LucideIcons.target, color: AdminTheme.info),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Divider(color: Color(0x1AFFFFFF)),
                    const SizedBox(height: 16),

                    SwitchListTile(
                      title: const Text('System Maintenance Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Temporarily display maintenance notice on mobile app launch', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 13)),
                      value: _maintenanceMode,
                      activeColor: AdminTheme.warning,
                      onChanged: (val) => setState(() => _maintenanceMode = val),
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.emerald,
                          foregroundColor: AdminTheme.textOnEmerald,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(LucideIcons.save, size: 18),
                        label: _isSaving
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AdminTheme.textOnEmerald))
                            : const Text('Save System Parameters', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        onPressed: _isSaving ? null : _saveSettings,
                      ),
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
