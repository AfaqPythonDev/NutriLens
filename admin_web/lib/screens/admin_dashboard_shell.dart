import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_auth_service.dart';
import '../views/analytics_view.dart';
import '../views/announcements_view.dart';
import '../views/feedback_view.dart';
import '../views/foods_view.dart';
import '../views/reports_view.dart';
import '../views/settings_view.dart';
import '../views/user_management_view.dart';

class AdminDashboardShell extends StatefulWidget {
  final VoidCallback onSignOut;

  const AdminDashboardShell({super.key, required this.onSignOut});

  @override
  State<AdminDashboardShell> createState() => _AdminDashboardShellState();
}

class _AdminDashboardShellState extends State<AdminDashboardShell> {
  final AdminAuthService _authService = AdminAuthService();
  int _selectedIndex = 0;

  final List<Widget> _views = [
    AnalyticsView(),
    const UserManagementView(),
    const FoodsView(),
    ReportsView(),
    const AnnouncementsView(),
    FeedbackView(),
    const SettingsView(),
  ];

  final List<_NavMenuItem> _menuItems = const [
    _NavMenuItem(title: 'Analytics Overview', icon: LucideIcons.layoutDashboard),
    _NavMenuItem(title: 'User Management', icon: LucideIcons.users),
    _NavMenuItem(title: 'Global Foods DB', icon: LucideIcons.salad),
    _NavMenuItem(title: 'Recognition Review', icon: LucideIcons.shieldAlert),
    _NavMenuItem(title: 'Announcements', icon: LucideIcons.megaphone),
    _NavMenuItem(title: 'User Feedback', icon: LucideIcons.messageSquare),
    _NavMenuItem(title: 'Admin Settings', icon: LucideIcons.settings),
  ];

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    widget.onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AdminTheme.bgBase,
      appBar: isDesktop
          ? null
          : AppBar(
              backgroundColor: AdminTheme.surface1,
              title: const Text('NutriLens Admin'),
            ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebarContent(user)),
      body: Row(
        children: [
          if (isDesktop)
            SizedBox(
              width: 260,
              child: _buildSidebarContent(user),
            ),
          Expanded(
            child: Container(
              color: AdminTheme.bgBase,
              child: _views[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent(User? user) {
    return Container(
      color: AdminTheme.surface1,
      child: Column(
        children: [
          // Logo Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AdminTheme.emeraldTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.shieldCheck, color: AdminTheme.emerald, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NutriLens', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AdminTheme.emeraldTint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('ADMIN PANEL', style: TextStyle(color: AdminTheme.emerald, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0x1AFFFFFF)),
          const SizedBox(height: 12),

          // Menu items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                final item = _menuItems[index];
                final isSelected = index == _selectedIndex;

                return Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? AdminTheme.emeraldTint : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      item.icon,
                      color: isSelected ? AdminTheme.emerald : AdminTheme.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        color: isSelected ? AdminTheme.emerald : AdminTheme.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1, color: Color(0x1AFFFFFF)),
          // User profile & Sign Out Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 16,
                      backgroundColor: AdminTheme.emeraldTint,
                      child: Icon(LucideIcons.userCheck, size: 16, color: AdminTheme.emerald),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Administrator', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(user?.email ?? 'admin@nutrilens.app', style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 11), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.textSecondary,
                      side: const BorderSide(color: Color(0x33FFFFFF)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(LucideIcons.logOut, size: 16),
                    label: const Text('Sign Out'),
                    onPressed: _handleSignOut,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavMenuItem {
  final String title;
  final IconData icon;

  const _NavMenuItem({required this.title, required this.icon});
}
