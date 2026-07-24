import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class AnnouncementsView extends StatefulWidget {
  const AnnouncementsView({super.key});

  @override
  State<AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<AnnouncementsView> {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();

  void _showCreateAnnouncementDialog() {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    bool active = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(LucideIcons.megaphone, color: AdminTheme.emerald),
                SizedBox(width: 10),
                Text('Create Broadcast Announcement'),
              ],
            ),
            content: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                  const SizedBox(height: 16),
                  TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message Body')),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Publish Immediately (Active)'),
                    value: active,
                    activeColor: AdminTheme.emerald,
                    onChanged: (val) => setDialogState(() => active = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.emerald, foregroundColor: AdminTheme.textOnEmerald),
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx);
                  await _firestoreService.addAnnouncement({
                    'title': titleCtrl.text.trim(),
                    'body': bodyCtrl.text.trim(),
                    'active': active,
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Broadcast announcement created!')));
                  }
                },
                child: const Text('Publish Announcement'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Broadcast Announcements', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
                  const SizedBox(height: 4),
                  Text('Publish in-app banner announcements to all mobile app users', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.emerald,
                  foregroundColor: AdminTheme.textOnEmerald,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('New Announcement', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: _showCreateAnnouncementDialog,
              ),
            ],
          ),
          const SizedBox(height: 24),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamAnnouncements(),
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
                          Icon(LucideIcons.megaphone, size: 48, color: AdminTheme.textTertiary),
                          SizedBox(height: 12),
                          Text('No Active Broadcast Announcements', style: TextStyle(color: AdminTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('Click "New Announcement" above to broadcast a message.', style: TextStyle(color: AdminTheme.textSecondary)),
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
                  final title = (data['title'] ?? 'Announcement').toString();
                  final body = (data['body'] ?? '').toString();
                  final active = (data['active'] as bool?) ?? true;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: active ? AdminTheme.emeraldTint : const Color(0x1AFFFFFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(LucideIcons.megaphone, color: active ? AdminTheme.emerald : AdminTheme.textTertiary, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(title, style: const TextStyle(color: AdminTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: active ? AdminTheme.emeraldTint : const Color(0x1AFFFFFF),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        active ? 'ACTIVE' : 'DRAFT',
                                        style: TextStyle(
                                          color: active ? AdminTheme.emerald : AdminTheme.textSecondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(body, style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Switch(
                                value: active,
                                activeColor: AdminTheme.emerald,
                                onChanged: (val) async {
                                  await _firestoreService.toggleAnnouncementActive(id, val);
                                },
                              ),
                              IconButton(
                                tooltip: 'Delete Announcement',
                                icon: const Icon(LucideIcons.trash2, color: AdminTheme.error, size: 18),
                                onPressed: () async {
                                  await _firestoreService.deleteAnnouncement(id);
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
