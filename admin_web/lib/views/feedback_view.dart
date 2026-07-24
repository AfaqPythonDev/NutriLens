import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class FeedbackView extends StatelessWidget {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();

  FeedbackView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('User Feedback & Support', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text('Read and resolve feedback submitted from the NutriLens mobile app', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamFeedback(),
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
                          Icon(LucideIcons.messageSquare, size: 48, color: AdminTheme.textTertiary),
                          SizedBox(height: 12),
                          Text('No User Feedback Received', style: TextStyle(color: AdminTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('User feedback messages will show up here.', style: TextStyle(color: AdminTheme.textSecondary)),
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
                  final message = (data['message'] ?? data['body'] ?? data['feedback'] ?? '').toString();
                  final email = (data['email'] ?? data['userEmail'] ?? 'Anonymous').toString();
                  final resolved = (data['resolved'] as bool?) ?? false;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: resolved ? AdminTheme.emeraldTint : const Color(0x1AFFFFFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              resolved ? LucideIcons.checkCircle2 : LucideIcons.messageSquare,
                              color: resolved ? AdminTheme.emerald : AdminTheme.warning,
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
                                    Text(email, style: const TextStyle(color: AdminTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: resolved ? AdminTheme.emeraldTint : const Color(0x1AFFFFFF),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        resolved ? 'RESOLVED' : 'NEW',
                                        style: TextStyle(
                                          color: resolved ? AdminTheme.emerald : AdminTheme.warning,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('"$message"', style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                icon: Icon(resolved ? LucideIcons.rotateCcw : LucideIcons.check, size: 16),
                                label: Text(resolved ? 'Unresolve' : 'Resolve'),
                                style: TextButton.styleFrom(
                                  foregroundColor: resolved ? AdminTheme.textSecondary : AdminTheme.emerald,
                                ),
                                onPressed: () async {
                                  await _firestoreService.markFeedbackResolved(id, !resolved);
                                },
                              ),
                              IconButton(
                                tooltip: 'Delete Feedback',
                                icon: const Icon(LucideIcons.trash2, color: AdminTheme.error, size: 18),
                                onPressed: () async {
                                  await _firestoreService.deleteFeedback(id);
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
