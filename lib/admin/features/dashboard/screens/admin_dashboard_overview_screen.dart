import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/core/widgets/pasabay_map_widget.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 02: Admin Dashboard Overview
class AdminDashboardOverviewScreen extends StatelessWidget {
  const AdminDashboardOverviewScreen({
    super.key,
    required this.onNavigateToSection,
  });

  final ValueChanged<int> onNavigateToSection;

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final needsAttention = dash.requests
        .where(
          (r) =>
              r.status == RequestStatus.pending ||
              r.status == RequestStatus.approved,
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard Overview',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryText,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Real-time summary across Customers, Riders, and Operations.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: dash.refresh,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Sync Data'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(120, 42),
                      backgroundColor: AppColors.primaryPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 6 KPI Statistics Cards
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _KpiCard(
                    title: 'Total Customers',
                    value: '${dash.totalCustomers}',
                    subtitle: 'Registered accounts',
                    icon: Icons.people_alt_outlined,
                    color: AppColors.primaryPurple,
                    width: isWide ? 210 : 170,
                  ),
                  _KpiCard(
                    title: 'Registered Riders',
                    value: '${dash.totalRiders}',
                    subtitle: '${dash.availableRidersCount} available now',
                    icon: Icons.two_wheeler_rounded,
                    color: AppColors.secondaryPurple,
                    width: isWide ? 210 : 170,
                  ),
                  _KpiCard(
                    title: 'Pending Requests',
                    value: '${dash.pendingRequestsCount}',
                    subtitle: 'Awaiting review',
                    icon: Icons.pending_actions_rounded,
                    color: AppColors.accentOrange,
                    width: isWide ? 210 : 170,
                  ),
                  _KpiCard(
                    title: 'Ongoing Deliveries',
                    value: '${dash.ongoingDeliveriesCount}',
                    subtitle: 'Active in transit',
                    icon: Icons.local_shipping_outlined,
                    color: AppColors.info,
                    width: isWide ? 210 : 170,
                  ),
                  _KpiCard(
                    title: 'Completed Requests',
                    value: '${dash.completedRequestsCount}',
                    subtitle: 'Successfully fulfilled',
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                    width: isWide ? 210 : 170,
                  ),
                  _KpiCard(
                    title: 'Total Revenue',
                    value:
                        '${AppStrings.currencySymbol}${dash.totalRevenue.toStringAsFixed(0)}',
                    subtitle: 'Verified payments',
                    icon: Icons.payments_outlined,
                    color: AppColors.success,
                    width: isWide ? 210 : 170,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Service Overview Strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _MiniStat('Local Deliveries', '${dash.localDeliveryCount}'),
                    _MiniStat('Errand Services', '${dash.errandServiceCount}'),
                    _MiniStat('Pending Approvals', '${dash.pendingApprovalsCount}'),
                    _MiniStat('Available Riders', '${dash.availableRidersCount}'),
                    _MiniStat('Busy Riders', '${dash.busyRidersCount}'),
                    _MiniStat('Offline Riders', '${dash.offlineRidersCount}'),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Map + Needs Attention Split (inspired by desktop dispatch layout)
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _DispatchMapCard(dash: dash),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 4,
                      child: _NeedsAttentionPanel(
                        requests: needsAttention,
                        onAssignTap: () => onNavigateToSection(5),
                        onApproveTap: () => onNavigateToSection(4),
                      ),
                    ),
                  ],
                )
              else ...[
                _DispatchMapCard(dash: dash),
                const SizedBox(height: 16),
                _NeedsAttentionPanel(
                  requests: needsAttention,
                  onAssignTap: () => onNavigateToSection(5),
                  onApproveTap: () => onNavigateToSection(4),
                ),
              ],
              const SizedBox(height: 18),

              // Analytics Charts (fl_chart)
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _WeeklyRequestsBarChart(dash: dash)),
                    const SizedBox(width: 16),
                    Expanded(child: _MonthlyRevenueLineChart(dash: dash)),
                  ],
                )
              else ...[
                _WeeklyRequestsBarChart(dash: dash),
                const SizedBox(height: 16),
                _MonthlyRevenueLineChart(dash: dash),
              ],
              const SizedBox(height: 18),

              // Recent System Activities
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent System Activities',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryText,
                          ),
                        ),
                        TextButton(
                          onPressed: () => onNavigateToSection(14),
                          child: const Text('View Activity Logs'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...dash.activityLogs.take(5).map(
                          (log) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.history_rounded,
                              color: AppColors.primaryPurple,
                              size: 20,
                            ),
                            title: Text(
                              '${log.action} • ${log.targetRef}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'By ${log.adminName} • ${DateFormat('MMM d, h:mm a').format(log.timestamp)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.width,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryPurple,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}

class _DispatchMapCard extends StatelessWidget {
  const _DispatchMapCard({required this.dash});

  final AdminDashboardProvider dash;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Operations Map (Leaflet / OpenStreetMap)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          const PasabayMapWidget(
            height: 260,
            pickupLabel: 'Active Hub / Pickup',
            destinationLabel: 'Customer Drop-off',
          ),
        ],
      ),
    );
  }
}

class _NeedsAttentionPanel extends StatelessWidget {
  const _NeedsAttentionPanel({
    required this.requests,
    required this.onAssignTap,
    required this.onApproveTap,
  });

  final List<RequestModel> requests;
  final VoidCallback onAssignTap;
  final VoidCallback onApproveTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.accentOrange,
                size: 20,
              ),
              const SizedBox(width: 6),
              const Text(
                'Needs Attention',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryText,
                ),
              ),
              const Spacer(),
              Text(
                '${requests.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (requests.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'All requests are assigned and on track.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            )
          else
            ...requests.take(3).map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              r.id,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                            const Spacer(),
                            StatusBadge(status: r.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${r.serviceName} • ${r.customerName}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: r.status == RequestStatus.pending
                                ? onApproveTap
                                : onAssignTap,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(34),
                            ),
                            child: Text(
                              r.status == RequestStatus.pending
                                  ? 'Review & Approve'
                                  : 'Assign Rider',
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
}

class _WeeklyRequestsBarChart extends StatelessWidget {
  const _WeeklyRequestsBarChart({required this.dash});

  final AdminDashboardProvider dash;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Local Delivery vs Errand Service',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 0:
                            return const Text(
                              'Local Delivery',
                              style: TextStyle(fontSize: 11),
                            );
                          case 1:
                            return const Text(
                              'Errand Service',
                              style: TextStyle(fontSize: 11),
                            );
                          case 2:
                            return const Text(
                              'Completed',
                              style: TextStyle(fontSize: 11),
                            );
                          default:
                            return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: dash.localDeliveryCount.toDouble(),
                        color: AppColors.primaryPurple,
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: dash.errandServiceCount.toDouble(),
                        color: AppColors.accentOrange,
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(
                        toY: dash.completedRequestsCount.toDouble(),
                        color: AppColors.success,
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyRevenueLineChart extends StatelessWidget {
  const _MonthlyRevenueLineChart({required this.dash});

  final AdminDashboardProvider dash;

  @override
  Widget build(BuildContext context) {
    final totalRev = dash.totalRevenue > 0 ? dash.totalRevenue : 225.0;
    return Container(
      height: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Revenue Trend',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primaryPurple,
                    barWidth: 3.5,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primaryPurple.withValues(alpha: 0.14),
                    ),
                    spots: [
                      const FlSpot(1, 75),
                      const FlSpot(2, 120),
                      const FlSpot(3, 195),
                      FlSpot(4, totalRev),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
