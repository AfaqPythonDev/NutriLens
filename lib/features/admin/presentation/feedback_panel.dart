import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../models/admin_models.dart';
import '../../../services/firebase/firestore_repository.dart';

class FeedbackPanel extends StatefulWidget {
  const FeedbackPanel({super.key});

  @override
  State<FeedbackPanel> createState() => _FeedbackPanelState();
}

class _FeedbackPanelState extends State<FeedbackPanel> {
  final FirestoreRepository _repository = FirestoreRepository();
  List<FeedbackModel> _feedbackList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFeedback();
  }

  Future<void> _fetchFeedback() async {
    setState(() => _isLoading = true);
    final feedback = await _repository.getFeedbackList();
    if (mounted) {
      setState(() {
        _feedbackList = feedback;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleResolved(FeedbackModel item) async {
    await _repository.toggleFeedbackResolved(item.id, !item.resolved);
    _fetchFeedback();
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
                    'User Feedback & Bug Reports',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'View user-submitted inquiries, feature requests, and bug reports.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(LucideIcons.refreshCw, color: AppColors.primary),
                onPressed: _fetchFeedback,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _feedbackList.isEmpty
                    ? Center(
                        child: Text('No feedback entries submitted yet.', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                      )
                    : ListView.separated(
                        itemCount: _feedbackList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final item = _feedbackList[i];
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
                                  backgroundColor: item.resolved ? AppColors.success.withOpacity(0.15) : Colors.amber.withOpacity(0.15),
                                  child: Icon(
                                    item.resolved ? LucideIcons.checkCircle : LucideIcons.messageSquare,
                                    color: item.resolved ? AppColors.success : Colors.amber,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            item.type.toUpperCase(),
                                            style: TextStyle(
                                              color: item.type == 'bug' ? AppColors.error : AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            item.userEmail.isNotEmpty ? item.userEmail : 'User ID: ${item.userId}',
                                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.message,
                                        style: const TextStyle(color: Colors.white, fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: item.resolved ? Colors.teal : Colors.amber.shade800,
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: Icon(item.resolved ? LucideIcons.rotateCcw : LucideIcons.check, size: 14),
                                  label: Text(item.resolved ? 'Reopen' : 'Mark Resolved', style: const TextStyle(fontSize: 12)),
                                  onPressed: () => _toggleResolved(item),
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
