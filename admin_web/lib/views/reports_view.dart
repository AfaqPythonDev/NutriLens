import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class ReportsView extends StatelessWidget {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();

  ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recognition Review Queue', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text('Review user-flagged meal recognitions and low-confidence Gemini AI classifications', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamReports(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AdminTheme.emerald)));
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(LucideIcons.checkCircle2, size: 48, color: AdminTheme.emerald),
                          SizedBox(height: 12),
                          Text('Review Queue Clean', style: TextStyle(color: AdminTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('No flagged image recognitions or pending reports.', style: TextStyle(color: AdminTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data();
                  final id = doc.id;
                  final foodName = (data['foodName'] ?? data['title'] ?? 'Unidentified Food').toString();
                  final userReason = (data['reason'] ?? data['notes'] ?? 'Incorrect classification').toString();
                  final status = (data['status'] ?? 'pending').toString();
                  final userEmail = (data['userEmail'] ?? 'Anonymous').toString();

                  final isPending = status == 'pending';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isPending ? AdminTheme.warning.withOpacity(0.15) : AdminTheme.emeraldTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isPending ? LucideIcons.alertTriangle : LucideIcons.checkCircle2,
                              color: isPending ? AdminTheme.warning : AdminTheme.emerald,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(foodName, style: const TextStyle(color: AdminTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isPending ? AdminTheme.warning.withOpacity(0.15) : AdminTheme.emeraldTint,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color: isPending ? AdminTheme.warning : AdminTheme.emerald,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('Reported by: $userEmail', style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13)),
                                const SizedBox(height: 4),
                                Text('Reason: "$userReason"', style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 12)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              if (isPending)
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AdminTheme.emerald,
                                    foregroundColor: AdminTheme.textOnEmerald,
                                  ),
                                  icon: const Icon(LucideIcons.check, size: 16),
                                  label: const Text('Approve & Resolve'),
                                  onPressed: () async {
                                    await _firestoreService.updateReportStatus(id, 'resolved');
                                  },
                                ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Delete Report',
                                icon: const Icon(LucideIcons.trash2, color: AdminTheme.error, size: 18),
                                onPressed: () async {
                                  await _firestoreService.deleteReport(id);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
