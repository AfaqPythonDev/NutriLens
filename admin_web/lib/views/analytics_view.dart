import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class AnalyticsView extends StatelessWidget {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();

  AnalyticsView({super.key});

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
                  Text('Dashboard Overview', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
                  const SizedBox(height: 4),
                  Text('Realtime telemetry & platform system statistics', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AdminTheme.emeraldTint,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AdminTheme.emerald.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(LucideIcons.activity, color: AdminTheme.emerald, size: 16),
                    SizedBox(width: 8),
                    Text('Live Telemetry Sync', style: TextStyle(color: AdminTheme.emerald, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Metric Stat Cards Grid
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamUsers(),
            builder: (context, usersSnapshot) {
              final totalUsers = usersSnapshot.data?.docs.length ?? 0;
              final disabledUsers = usersSnapshot.data?.docs.where((d) => d.data()['disabled'] == true).length ?? 0;

              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestoreService.streamFoods(),
                builder: (context, foodsSnapshot) {
                  final totalFoods = foodsSnapshot.data?.docs.length ?? 0;

                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _firestoreService.streamReports(),
                    builder: (context, reportsSnapshot) {
                      final totalReports = reportsSnapshot.data?.docs.length ?? 0;
                      final pendingReports = reportsSnapshot.data?.docs.where((d) => (d.data()['status'] ?? 'pending') == 'pending').length ?? 0;

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 900;
                          return GridView.count(
                            crossAxisCount: isWide ? 4 : 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            shrinkWrap: true,
                            childAspectRatio: isWide ? 1.8 : 1.5,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _buildStatCard(
                                title: 'Registered Users',
                                value: '$totalUsers',
                                subtitle: '$disabledUsers banned/suspended',
                                icon: LucideIcons.users,
                                color: AdminTheme.emerald,
                              ),
                              _buildStatCard(
                                title: 'Verified Food Database',
                                value: '$totalFoods',
                                subtitle: 'Global USDA & custom items',
                                icon: LucideIcons.salad,
                                color: AdminTheme.info,
                              ),
                              _buildStatCard(
                                title: 'Recognition Review Queue',
                                value: '$pendingReports',
                                subtitle: '$totalReports total flagged reports',
                                icon: LucideIcons.shieldAlert,
                                color: AdminTheme.warning,
                              ),
                              _buildStatCard(
                                title: 'System Status',
                                value: '99.9%',
                                subtitle: 'Firebase nutrilens-c590d',
                                icon: LucideIcons.server,
                                color: AdminTheme.emeraldBright,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
          const SizedBox(height: 32),

          // Analytics Charts Row
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: isWide ? 6 : 0,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Platform Activity Trend', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text('Weekly meal logging & recognition queries', style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 240,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(
                                    show: true,
                                    drawVerticalLine: false,
                                    getDrawingHorizontalLine: (val) => FlLine(color: const Color(0x1AFFFFFF), strokeWidth: 1),
                                  ),
                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 36,
                                        getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 11)),
                                      ),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (v, _) {
                                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                          final idx = v.toInt() % days.length;
                                          return Text(days[idx], style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 11));
                                        },
                                      ),
                                    ),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: const [
                                        FlSpot(0, 120),
                                        FlSpot(1, 240),
                                        FlSpot(2, 180),
                                        FlSpot(3, 390),
                                        FlSpot(4, 310),
                                        FlSpot(5, 480),
                                        FlSpot(6, 560),
                                      ],
                                      isCurved: true,
                                      color: AdminTheme.emerald,
                                      barWidth: 3,
                                      dotData: const FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: AdminTheme.emerald.withOpacity(0.15),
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
                  ),
                  if (isWide) const SizedBox(width: 16) else const SizedBox(height: 16),
                  Expanded(
                    flex: isWide ? 4 : 0,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Macro Distribution Average', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text('Logged daily macronutrient breakdown', style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 240,
                              child: BarChart(
                                BarChartData(
                                  gridData: const FlGridData(show: false),
                                  borderData: FlBorderData(show: false),
                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (v, _) {
                                          const labels = ['Protein', 'Carbs', 'Fat'];
                                          if (v.toInt() < labels.length) {
                                            return Text(labels[v.toInt()], style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 12));
                                          }
                                          return const Text('');
                                        },
                                      ),
                                    ),
                                  ),
                                  barGroups: [
                                    BarChartGroupData(
                                      x: 0,
                                      barRods: [BarChartRodData(toY: 140, color: AdminTheme.emerald, width: 24, borderRadius: BorderRadius.circular(6))],
                                    ),
                                    BarChartGroupData(
                                      x: 1,
                                      barRods: [BarChartRodData(toY: 210, color: AdminTheme.warning, width: 24, borderRadius: BorderRadius.circular(6))],
                                    ),
                                    BarChartGroupData(
                                      x: 2,
                                      barRods: [BarChartRodData(toY: 65, color: AdminTheme.info, width: 24, borderRadius: BorderRadius.circular(6))],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: AdminTheme.textTertiary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
