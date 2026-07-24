import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/firebase/firestore_repository.dart';
import 'admin_settings_panel.dart';
import 'announcements_panel.dart';
import 'feedback_panel.dart';
import 'food_database_panel.dart';
import 'moderation_panel.dart';
import 'user_management_panel.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback onSignOut;
  const AdminDashboardScreen({super.key, required this.onSignOut});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirestoreRepository _repository = FirestoreRepository();
  final AuthRepository _authRepo = AuthRepository();

  int _selectedNavIndex = 0;
  Map<String, dynamic> _analytics = {
    'totalUsers': 0,
    'activeUsers': 0,
    'totalFoods': 0,
    'pendingReports': 0,
    'openFeedback': 0,
  };
  bool _isLoadingAnalytics = true;

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    setState(() => _isLoadingAnalytics = true);
    final data = await _repository.getAdminAnalytics();
    if (mounted) {
      setState(() {
        _analytics = data;
        _isLoadingAnalytics = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Row(
        children: [
          // Sidebar Navigation
          Container(
            width: 240,
            color: const Color(0xFF1E293B),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(LucideIcons.shieldAlert, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'NutriLens Admin',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white10, height: 1),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      _buildNavItem(0, 'Dashboard Overview', LucideIcons.layoutDashboard),
                      _buildNavItem(1, 'User Management', LucideIcons.users),
                      _buildNavItem(2, 'Food Database', LucideIcons.utensils),
                      _buildNavItem(3, 'Recognition Review', LucideIcons.checkSquare, badgeCount: _analytics['pendingReports']),
                      _buildNavItem(4, 'Announcements', LucideIcons.megaphone),
                      _buildNavItem(5, 'User Feedback', LucideIcons.messageSquare, badgeCount: _analytics['openFeedback']),
                      _buildNavItem(6, 'Admin Settings', LucideIcons.settings),
                    ],
                  ),
                ),

                const Divider(color: Colors.white10, height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.logOut, color: AppColors.error),
                  title: const Text('Sign Out Admin', style: TextStyle(color: AppColors.error, fontSize: 14)),
                  onTap: () async {
                    await _authRepo.signOut();
                    widget.onSignOut();
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // Main View Content
          Expanded(
            child: _buildMainView(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, String title, IconData icon, {int? badgeCount}) {
    final isSelected = _selectedNavIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: isSelected ? AppColors.primary : Colors.white60, size: 20),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.primary : Colors.white85,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        trailing: (badgeCount != null && badgeCount > 0)
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              )
            : null,
        onTap: () => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildMainView() {
    return switch (_selectedNavIndex) {
      0 => _buildOverviewTab(),
      1 => const UserManagementPanel(),
      2 => const FoodDatabasePanel(),
      3 => const ModerationPanel(),
      4 => const AnnouncementsPanel(),
      5 => const FeedbackPanel(),
      6 => const AdminSettingsPanel(),
      _ => _buildOverviewTab(),
    };
  }

  Widget _buildOverviewTab() {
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
                    'Dashboard Analytics',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'Real-time overview of app metrics, user signups, and scan volume.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(LucideIcons.refreshCw, color: AppColors.primary),
                onPressed: _fetchAnalytics,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Metric Cards
          Row(
            children: [
              Expanded(child: _buildMetricCard('Total Users', '${_analytics['totalUsers']}', LucideIcons.users, AppColors.primary)),
              const SizedBox(width: 16),
              Expanded(child: _buildMetricCard('Active Users', '${_analytics['activeUsers']}', LucideIcons.userCheck, AppColors.success)),
              const SizedBox(width: 16),
              Expanded(child: _buildMetricCard('Verified Foods', '${_analytics['totalFoods']}', LucideIcons.utensils, Colors.amber)),
              const SizedBox(width: 16),
              Expanded(child: _buildMetricCard('Pending Review', '${_analytics['pendingReports']}', LucideIcons.alertTriangle, AppColors.error)),
            ],
          ),
          const SizedBox(height: 28),

          // Signups Analytics Chart (fl_chart)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'User Signups & Scans Activity (Last 7 Days)',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Icon(LucideIcons.trendingUp, color: AppColors.primary, size: 18),
                          SizedBox(width: 6),
                          Text('+24% Growth', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (val) => FlLine(color: Colors.white10, strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 11))),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, _) {
                                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                final idx = val.toInt() % days.length;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(days[idx], style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                );
                              },
                            ),
                          ),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: 6,
                        minY: 0,
                        maxY: 50,
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 10),
                              FlSpot(1, 15),
                              FlSpot(2, 22),
                              FlSpot(3, 18),
                              FlSpot(4, 32),
                              FlSpot(5, 41),
                              FlSpot(6, 48),
                            ],
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 4,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primary.withOpacity(0.15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
