import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/colors.dart';
import '../../../models/admin_models.dart';
import '../../../models/food_db_item.dart';
import '../../../services/firebase/firestore_repository.dart';

class ModerationPanel extends StatefulWidget {
  const ModerationPanel({super.key});

  @override
  State<ModerationPanel> createState() => _ModerationPanelState();
}

class _ModerationPanelState extends State<ModerationPanel> {
  final FirestoreRepository _repository = FirestoreRepository();
  List<RecognitionReportModel> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    setState(() => _isLoading = true);
    final reports = await _repository.getReports();
    if (mounted) {
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    }
  }

  Future<void> _resolveAndAddToDb(RecognitionReportModel report) async {
    final nameController = TextEditingController(text: report.correctedName.isNotEmpty ? report.correctedName : report.detectedName);
    final caloriesController = TextEditingController(text: report.macros['calories']?.toString() ?? '0');
    final proteinController = TextEditingController(text: report.macros['protein']?.toString() ?? '0');
    final carbsController = TextEditingController(text: report.macros['carbs']?.toString() ?? '0');
    final fatController = TextEditingController(text: report.macros['fat']?.toString() ?? '0');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Review & Add to Global Database', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Corrected Food Name', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: caloriesController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Calories', labelStyle: TextStyle(color: Colors.white70)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: proteinController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Protein (g)', labelStyle: TextStyle(color: Colors.white70)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: carbsController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Carbs (g)', labelStyle: TextStyle(color: Colors.white70)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: fatController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Fat (g)', labelStyle: TextStyle(color: Colors.white70)),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
            onPressed: () async {
              final verifiedFood = FoodDbItem(
                id: const Uuid().v4(),
                name: nameController.text.trim(),
                calories: double.tryParse(caloriesController.text.trim()) ?? 0.0,
                protein: double.tryParse(proteinController.text.trim()) ?? 0.0,
                carbs: double.tryParse(carbsController.text.trim()) ?? 0.0,
                fat: double.tryParse(fatController.text.trim()) ?? 0.0,
                servingSize: 100.0,
                servingUnit: 'g',
                isVerified: true,
                updatedAt: DateTime.now(),
              );

              await _repository.resolveReport(report.id, verifiedFood: verifiedFood);
              if (mounted) Navigator.pop(ctx);
              _fetchReports();
            },
            child: const Text('Approve & Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingReports = _reports.where((r) => !r.resolved).toList();

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recognition Review & Moderation Queue',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'Review low-confidence AI scans & user corrections to improve dataset accuracy.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(LucideIcons.refreshCw, color: AppColors.primary),
                onPressed: _fetchReports,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : pendingReports.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.checkCircle2, color: AppColors.primary, size: 48),
                            const SizedBox(height: 12),
                            Text('Queue is clear! No pending recognition reviews.', style: TextStyle(color: Colors.white.withOpacity(0.6))),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: pendingReports.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final report = pendingReports[i];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.amber.withOpacity(0.2),
                                  child: const Icon(LucideIcons.helpCircle, color: Colors.amber),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Detected: ${report.detectedName}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                      if (report.correctedName.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'User Suggestion: ${report.correctedName}',
                                          style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        'Confidence: ${(report.confidence * 100).toStringAsFixed(1)}% | User ID: ${report.userId}',
                                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.black,
                                  ),
                                  icon: const Icon(LucideIcons.check, size: 16),
                                  label: const Text('Review & Add to DB'),
                                  onPressed: () => _resolveAndAddToDb(report),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
