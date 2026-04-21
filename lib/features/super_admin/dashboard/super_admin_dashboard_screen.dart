import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../shared/super_admin_layout.dart';
import 'super_admin_provider.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class SuperAdminDashboardScreen extends ConsumerWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(superAdminStatsProvider);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return SuperAdminLayout(
      currentPath: '/super-admin/dashboard',
      child: statsAsync.when(
        data: (stats) => RefreshIndicator(
          onRefresh: () => ref.refresh(superAdminStatsProvider.future),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('System Overview', style: AppTextStyles.h2),
                          const SizedBox(height: 4),
                          Text('Platform performance and growth across all restaurants', style: AppTextStyles.bodyMedium),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () => _exportReport(context, stats),
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Export Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.platformAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        minimumSize: Size.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Stats Section
                isMobile 
                  ? Column(
                      children: [
                        _buildStatCard(
                          context,
                          'Total Restaurants', 
                          stats['totalRestaurants']?.toString() ?? '0', 
                          Icons.business, 
                          AppColors.info,
                          () => context.go('/super-admin/restaurants'),
                        ),
                        const SizedBox(height: 16),
                        _buildStatCard(
                          context,
                          'Active Restaurants', 
                          stats['activeRestaurants']?.toString() ?? '0', 
                          Icons.check_circle_outline, 
                          AppColors.success,
                          () => context.go('/super-admin/restaurants'),
                        ),
                        const SizedBox(height: 16),
                        _buildStatCard(
                          context,
                          'Monthly Revenue', 
                          '₹${stats['totalRevenue']?.toStringAsFixed(0) ?? '0'}', 
                          Icons.payments_outlined, 
                          AppColors.platformAccent,
                          () => context.go('/super-admin/analytics'),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Total Restaurants', 
                            stats['totalRestaurants']?.toString() ?? '0', 
                            Icons.business, 
                            AppColors.info,
                            () => context.go('/super-admin/restaurants'),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Active Restaurants', 
                            stats['activeRestaurants']?.toString() ?? '0', 
                            Icons.check_circle_outline, 
                            AppColors.success,
                            () => context.go('/super-admin/restaurants'),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Monthly Revenue', 
                            '₹${stats['totalRevenue']?.toStringAsFixed(0) ?? '0'}', 
                            Icons.payments_outlined, 
                            AppColors.platformAccent,
                            () => context.go('/super-admin/analytics'),
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 32),
                
                // Charts Section
                isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildChartContainer(
                          title: 'Platform Revenue',
                          subtitle: 'Monthly revenue growth (Last 6 Months)',
                          child: _RevenueBarChart(data: stats['revenueTrend'] ?? []),
                        ),
                        const SizedBox(height: 24),
                        _buildChartContainer(
                          title: 'Orders Trend',
                          subtitle: 'Volume of orders over time',
                          child: _OrdersLineChart(data: stats['ordersTrend'] ?? []),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildChartContainer(
                            title: 'Platform Revenue',
                            subtitle: 'Monthly revenue growth (Last 6 Months)',
                            child: _RevenueBarChart(data: stats['revenueTrend'] ?? []),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 2,
                          child: _buildChartContainer(
                            title: 'Orders Trend',
                            subtitle: 'Volume of orders over time',
                            child: _OrdersLineChart(data: stats['ordersTrend'] ?? []),
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 32),
                
                // Tables Row
                _buildChartContainer(
                  title: 'Top Performing Restaurants',
                  subtitle: 'Based on cumulative revenue and order volume',
                  child: _TopRestaurantsTable(restaurants: stats['topPerformingRestaurants'] ?? []),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.platformAccent)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: AppTextStyles.h2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(title, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exportReport(BuildContext context, Map<String, dynamic> stats) {
    final totalRestaurants = stats['totalRestaurants'] ?? 0;
    final activeRestaurants = stats['activeRestaurants'] ?? 0;
    final totalRevenue = (stats['totalRevenue'] as num?)?.toDouble() ?? 0.0;
    final totalOrders = stats['totalOrders'] ?? 0;
    final todayOrders = stats['todayOrders'] ?? 0;
    final revenueTrend = stats['revenueTrend'] as List<dynamic>? ?? [];
    final ordersTrend = stats['ordersTrend'] as List<dynamic>? ?? [];
    final topRestaurants = stats['topPerformingRestaurants'] as List<dynamic>? ?? [];

    final buffer = StringBuffer();
    buffer.writeln('SimplISS Platform Report');
    buffer.writeln('Generated: ${DateTime.now().toIso8601String().split('.').first}');
    buffer.writeln('');
    buffer.writeln('--- Summary ---');
    buffer.writeln('Total Restaurants: $totalRestaurants');
    buffer.writeln('Active Restaurants: $activeRestaurants');
    buffer.writeln('Total Revenue: ₹${totalRevenue.toStringAsFixed(0)}');
    buffer.writeln('Total Orders: $totalOrders');
    buffer.writeln('Today Orders: $todayOrders');
    buffer.writeln('');
    buffer.writeln('--- Revenue trend (last 6 months) ---');
    for (final e in revenueTrend) {
      buffer.writeln('${e['month']}: ₹${(e['amount'] as num).toStringAsFixed(0)}');
    }
    buffer.writeln('');
    buffer.writeln('--- Orders trend ---');
    for (final e in ordersTrend) {
      buffer.writeln('${e['month']}: ${e['count']}');
    }
    buffer.writeln('');
    buffer.writeln('--- Top performing restaurants ---');
    for (final r in topRestaurants) {
      buffer.writeln('${r['name']}: ${r['orders']} orders, ₹${r['revenue']} revenue');
    }
    final report = buffer.toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Platform Report'),
        content: SingleChildScrollView(
          child: SelectableText(report, style: AppTextStyles.bodySmall),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: report));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report copied to clipboard.')));
              Navigator.pop(ctx);
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy to clipboard'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.platformAccent, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildChartContainer({required String title, required String subtitle, required Widget child}) {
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
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.bodySmall),
          const SizedBox(height: 32),
          SizedBox(height: 300, child: child),
        ],
      ),
    );
  }
}

class _RevenueBarChart extends StatelessWidget {
  final List<dynamic> data;
  const _RevenueBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Center(child: Text('No data available'));

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: data.fold<double>(0, (prev, element) => (element['amount'] as num).toDouble() > prev ? (element['amount'] as num).toDouble() : prev) * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < 0 || value.toInt() >= data.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(data[value.toInt()]['month'], style: AppTextStyles.bodySmall),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(data.length, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: (data[index]['amount'] as num).toDouble(),
                color: AppColors.platformAccent,
                width: 30,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _OrdersLineChart extends StatelessWidget {
  final List<dynamic> data;
  const _OrdersLineChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Center(child: Text('No data available'));

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < 0 || value.toInt() >= data.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(data[value.toInt()]['month'], style: AppTextStyles.bodySmall),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(data.length, (index) {
              return FlSpot(index.toDouble(), (data[index]['count'] as num).toDouble());
            }),
            isCurved: true,
            color: AppColors.platformAccent,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.platformAccent.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopRestaurantsTable extends StatelessWidget {
  final List<dynamic> restaurants;
  const _TopRestaurantsTable({required this.restaurants});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.divider),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppColors.platformBackground.withOpacity(0.5)),
            columns: [
              DataColumn(label: Text('Restaurant', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Orders', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Revenue', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            ],
            rows: restaurants.map((r) {
              return DataRow(cells: [
                DataCell(Text(r['name'] ?? 'Unknown', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600))),
                DataCell(Text(r['orders']?.toString() ?? '0', style: AppTextStyles.bodyMedium)),
                DataCell(Text('₹${r['revenue'] ?? '0'}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.success, fontWeight: FontWeight.bold))),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
