import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/colors.dart';
import '../../../models/admin_models.dart';
import '../../../services/firebase/firestore_repository.dart';

class AnnouncementsPanel extends StatefulWidget {
  const AnnouncementsPanel({super.key});

  @override
  State<AnnouncementsPanel> createState() => _AnnouncementsPanelState();
}

class _AnnouncementsPanelState extends State<AnnouncementsPanel> {
  final FirestoreRepository _repository = FirestoreRepository();
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    setState(() => _isLoading = true);
    final announcements = await _repository.getAnnouncements();
    if (mounted) {
      setState(() {
        _announcements = announcements;
        _isLoading = false;
      });
    }
  }

  Future<void> _openAnnouncementDialog([AnnouncementModel? existing]) async {
    final titleController = TextEditingController(text: existing?.title ?? '');
    final bodyController = TextEditingController(text: existing?.body ?? '');
    bool active = existing?.active ?? true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text(existing == null ? 'New Announcement' : 'Edit Announcement', style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Title', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Message Body', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Active (Visible in App)', style: TextStyle(color: Colors.white)),
                value: active,
                activeColor: AppColors.primary,
                onChanged: (val) => setDialogState(() => active = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
              onPressed: () async {
                final title = titleController.text.trim();
                final body = bodyController.text.trim();
                if (title.isEmpty || body.isEmpty) return;

                final item = AnnouncementModel(
                  id: existing?.id ?? const Uuid().v4(),
                  title: title,
                  body: body,
                  active: active,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );

                await _repository.saveAnnouncement(item);
                if (mounted) Navigator.pop(ctx);
                _fetchAnnouncements();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAnnouncement(String id) async {
    await _repository.deleteAnnouncement(id);
    _fetchAnnouncements();
  }

  @override
  Widget build(BuildContext context) {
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
                    'Announcements & Diet Tips',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'Broadcast messages or seasonal diet tips directly to mobile app home screens.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Create Announcement'),
                onPressed: () => _openAnnouncementDialog(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _announcements.isEmpty
                    ? Center(
                        child: Text('No announcements broadcasted yet.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                      )
                    : ListView.separated(
                        itemCount: _announcements.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final item = _announcements[i];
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
                                  backgroundColor: item.active ? AppColors.primary.withOpacity(0.15) : Colors.white10,
                                  child: Icon(LucideIcons.megaphone, color: item.active ? AppColors.primary : Colors.white38, size: 20),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(item.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: item.active ? AppColors.primary.withOpacity(0.2) : Colors.white10,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item.active ? 'ACTIVE' : 'INACTIVE',
                                              style: TextStyle(
                                                color: item.active ? AppColors.primary : Colors.white38,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(item.body, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.edit2, color: Colors.white70, size: 18),
                                  onPressed: () => _openAnnouncementDialog(item),
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.trash2, color: AppColors.error, size: 18),
                                  onPressed: () => _deleteAnnouncement(item.id),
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
