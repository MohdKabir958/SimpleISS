import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reports_provider.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(dailyStateProvider);
              ref.invalidate(monthlyStateProvider);
              ref.invalidate(popularItemsProvider);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSalesSummary(ref),
            const SizedBox(height: 24),
            Text('Popular Items', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            _buildPopularItems(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesSummary(WidgetRef ref) {
    final dailyAsync = ref.watch(dailyStateProvider);
    final monthlyAsync = ref.watch(monthlyStateProvider);

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Today\'s Sales',
            dailyAsync,
            (data) => '₹${data['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
            Icons.today,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            'Monthly Sales',
            monthlyAsync,
            (data) => '₹${data['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
            Icons.calendar_month,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    AsyncValue<Map<String, dynamic>> asyncValue,
    String Function(Map<String, dynamic>) formatter,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(title, style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(height: 12),
            asyncValue.when(
              data: (data) => Text(formatter(data), style: AppTextStyles.h2),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => const Text('Error', style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularItems(WidgetRef ref) {
    final itemsAsync = ref.watch(popularItemsProvider);

    return itemsAsync.when(
      data: (items) {
        if (items.isEmpty) return const Center(child: Text('No data yet'));
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              title: Text(item['itemName'], style: AppTextStyles.bodyMedium),
              subtitle: Text('Sold: ${item['totalQuantity']}', style: AppTextStyles.caption),
              trailing: Text('₹${item['totalRevenue']?.toStringAsFixed(2)}', 
                style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
