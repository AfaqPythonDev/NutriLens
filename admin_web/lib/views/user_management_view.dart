import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class UserManagementView extends StatefulWidget {
  const UserManagementView({super.key});

  @override
  State<UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<UserManagementView> {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDeleteUser(String uid, String email) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.trash2, color: AdminTheme.error),
            SizedBox(width: 10),
            Text('Delete User Document?'),
          ],
        ),
        content: Text('Are you sure you want to delete user "$email" ($uid)? This will remove their Firestore profile document permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.error, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await _firestoreService.deleteUser(uid);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('User document $email deleted.')),
                );
              }
            },
            child: const Text('Delete Permanently'),
          ),
        ],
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
          Text('User Management', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text('Inspect user accounts, manage role permissions, ban abusive accounts, or purge data.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),

          // Search Input Header
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
            style: const TextStyle(color: AdminTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search by user name, email, or UID...',
              prefixIcon: const Icon(LucideIcons.search, color: AdminTheme.textSecondary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(LucideIcons.x, color: AdminTheme.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),

          // Users Table Stream
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AdminTheme.emerald)));
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error loading users: ${snapshot.error}', style: const TextStyle(color: AdminTheme.error)));
              }

              final docs = snapshot.data?.docs ?? [];
              final filteredDocs = docs.where((doc) {
                final data = doc.data();
                final name = (data['name'] ?? data['fullName'] ?? '').toString().toLowerCase();
                final email = (data['email'] ?? '').toString().toLowerCase();
                final uid = doc.id.toLowerCase();
                return _searchQuery.isEmpty || name.contains(_searchQuery) || email.contains(_searchQuery) || uid.contains(_searchQuery);
              }).toList();

              if (filteredDocs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(LucideIcons.users, size: 48, color: AdminTheme.textTertiary),
                          const SizedBox(height: 12),
                          const Text('No users matching search query', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Card(
                child: SizedBox(
                  width: double.infinity,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 20,
                    columns: const [
                      DataColumn(label: Text('User Profile', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Role', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: filteredDocs.map((doc) {
                      final data = doc.data();
                      final uid = doc.id;
                      final name = (data['name'] ?? data['fullName'] ?? 'Gym Member').toString();
                      final email = (data['email'] ?? 'No email').toString();
                      final role = (data['role'] ?? 'user').toString();
                      final disabled = (data['disabled'] as bool?) ?? false;

                      final isAdmin = role == 'admin';

                      return DataRow(
                        cells: [
                          DataCell(
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: isAdmin ? AdminTheme.emeraldTint : AdminTheme.surface3,
                                  child: Icon(
                                    isAdmin ? LucideIcons.shieldCheck : LucideIcons.user,
                                    size: 18,
                                    color: isAdmin ? AdminTheme.emerald : AdminTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(name, style: const TextStyle(color: AdminTheme.textPrimary, fontWeight: FontWeight.w600)),
                                    Text(uid, style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(email, style: const TextStyle(color: AdminTheme.textSecondary))),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isAdmin ? AdminTheme.emeraldTint : const Color(0x1AFFFFFF),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: isAdmin ? AdminTheme.emerald.withOpacity(0.4) : Colors.transparent),
                              ),
                              child: Text(
                                role.toUpperCase(),
                                style: TextStyle(
                                  color: isAdmin ? AdminTheme.emerald : AdminTheme.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: disabled ? AdminTheme.error.withOpacity(0.15) : AdminTheme.emeraldTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                disabled ? 'BANNED' : 'ACTIVE',
                                style: TextStyle(
                                  color: disabled ? AdminTheme.error : AdminTheme.emerald,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Promote/Demote Role Button
                                IconButton(
                                  tooltip: isAdmin ? 'Demote to User' : 'Promote to Admin',
                                  icon: Icon(
                                    isAdmin ? LucideIcons.shieldOff : LucideIcons.shieldPlus,
                                    color: isAdmin ? AdminTheme.warning : AdminTheme.emerald,
                                    size: 18,
                                  ),
                                  onPressed: () async {
                                    final newRole = isAdmin ? 'user' : 'admin';
                                    await _firestoreService.updateUserRole(uid, newRole);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Updated $name role to "$newRole"')),
                                      );
                                    }
                                  },
                                ),
                                // Ban/Unban Toggle Button
                                IconButton(
                                  tooltip: disabled ? 'Unban Account' : 'Ban Account',
                                  icon: Icon(
                                    disabled ? LucideIcons.checkCircle2 : LucideIcons.ban,
                                    color: disabled ? AdminTheme.emerald : AdminTheme.error,
                                    size: 18,
                                  ),
                                  onPressed: () async {
                                    await _firestoreService.setUserDisabled(uid, !disabled);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(disabled ? 'Unbanned account $name' : 'Banned account $name')),
                                      );
                                    }
                                  },
                                ),
                                // Delete Document Button
                                IconButton(
                                  tooltip: 'Delete User Document',
                                  icon: const Icon(LucideIcons.trash2, color: AdminTheme.textTertiary, size: 18),
                                  onPressed: () => _confirmDeleteUser(uid, email),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
