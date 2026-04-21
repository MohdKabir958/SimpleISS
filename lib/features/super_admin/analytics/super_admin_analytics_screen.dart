import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../dashboard/super_admin_provider.dart';
import '../shared/super_admin_layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class SuperAdminAnalyticsScreen extends ConsumerWidget {
  const SuperAdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(superAdminStatsProvider);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return SuperAdminLayout(
      currentPath: '/super-admin/analytics',
      child: statsAsync.when(
        data: (stats) => SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Platform Analytics', style: AppTextStyles.h2),
              const SizedBox(height: 4),
              Text('In-depth performance metrics and platform growth analysis', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 32),
              _buildMetricSummary(stats, isMobile),
              const SizedBox(height: 32),
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildRevenueChart(stats['revenueTrend'] ?? []),
                        const SizedBox(height: 24),
                        _buildOrderDistribution(stats),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildRevenueChart(stats['revenueTrend'] ?? [])),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: _buildOrderDistribution(stats)),
                      ],
                    ),
              const SizedBox(height: 32),
              _buildPerformanceTable(stats['topPerformingRestaurants'] ?? []),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.platformAccent)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildMetricSummary(Map<String, dynamic> stats, bool isMobile) {
    final totalRevenue = (stats['totalRevenue'] as num?)?.toDouble() ?? 0.0;
    final totalOrders = (stats['totalOrders'] as int?) ?? 0;
    final avgOrder = totalOrders > 0 ? totalRevenue / totalOrders : 0.0;
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMetricCard('Total Revenue', '₹${totalRevenue.toStringAsFixed(0)}', '', true, isMobile),
          const SizedBox(height: 16),
          _buildMetricCard('Total Orders', '$totalOrders', '', true, isMobile),
          const SizedBox(height: 16),
          _buildMetricCard('Avg. Order', '₹${avgOrder.toStringAsFixed(0)}', '', true, isMobile),
          const SizedBox(height: 16),
          _buildMetricCard('Active Restaurants', '${stats['activeRestaurants'] ?? stats['totalRestaurants'] ?? 0}', '', true, isMobile),
        ],
      );
    }
    return Row(
      children: [
        _buildMetricCard('Total Revenue', '₹${totalRevenue.toStringAsFixed(0)}', '', true, isMobile),
        const SizedBox(width: 20),
        _buildMetricCard('Total Orders', '$totalOrders', '', true, isMobile),
        const SizedBox(width: 20),
        _buildMetricCard('Avg. Order', '₹${avgOrder.toStringAsFixed(0)}', '', true, isMobile),
        const SizedBox(width: 20),
        _buildMetricCard('Active Restaurants', '${stats['activeRestaurants'] ?? stats['totalRestaurants'] ?? 0}', '', true, isMobile),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, String growth, bool isPositive, bool isMobile) {
    final card = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.platformTextSecondary)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value, style: AppTextStyles.h2),
              if (growth.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isPositive ? Colors.green : Colors.red).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(growth, style: TextStyle(color: isPositive ? Colors.green[700] : Colors.red[700], fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
    return isMobile ? card : Expanded(child: card);
  }
  Widget _buildRevenueChart(List<dynamic> trend) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Growth', style: AppTextStyles.h3),
          const SizedBox(height: 32),
          SizedBox(
            height: 300,
            child: trend.isEmpty
                ? const Center(child: Text('No revenue data'))
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: AppColors.divider, strokeWidth: 1)),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= trend.length) return const SizedBox();
                              return Text(trend[i]['month']?.toString().substring(0, 3) ?? '', style: AppTextStyles.bodySmall);
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: trend.asMap().entries.map((e) {
                            final amount = e.value['amount'] ?? e.value['revenue'] ?? 0;
                            return FlSpot(e.key.toDouble(), (amount as num).toDouble());
                          }).toList(),
                          isCurved: true,
                          color: AppColors.platformAccent,
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: AppColors.platformAccent.withOpacity(0.1)),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDistribution(Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Plan Distribution', style: AppTextStyles.h3),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(value: 65, color: Colors.orange, title: 'Pro', radius: 50, titleStyle: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 35, color: Colors.blue, title: 'Lite', radius: 45, titleStyle: AppTextStyles.bodySmall.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
                sectionsSpace: 4,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildLegendItem('Pro Plan (Paid)', Colors.orange),
          const SizedBox(height: 8),
          _buildLegendItem('Lite/Trial', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _buildPerformanceTable(List<dynamic> restaurants) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Performing Restaurants', style: AppTextStyles.h3),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text('Restaurant', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Revenue', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Orders', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Growth', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
                ],
                rows: restaurants.map((r) {
                  final revenue = (r['revenue'] as num?)?.toDouble() ?? 0.0;
                  final orders = r['orders'] ?? 0;
                  final growth = r['growth'];
                  return DataRow(cells: [
                    DataCell(Text(r['name'] ?? '-', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600))),
                    DataCell(Text('₹${revenue.toStringAsFixed(0)}', style: AppTextStyles.bodyMedium)),
                    DataCell(Text('$orders', style: AppTextStyles.bodyMedium)),
                    DataCell(growth != null ? Text('+$growth%', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)) : Text('—', style: AppTextStyles.bodySmall)),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
