import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/super_admin_provider.dart';
import '../shared/super_admin_layout.dart';
import '../shared/scrollable_admin_table.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class SubscriptionManagementScreen extends ConsumerStatefulWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  ConsumerState<SubscriptionManagementScreen> createState() => _SubscriptionManagementScreenState();
}

class _SubscriptionManagementScreenState extends ConsumerState<SubscriptionManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(allRestaurantsProvider);

    return SuperAdminLayout(
      currentPath: '/super-admin/subscriptions',
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Subscriptions', style: AppTextStyles.h2),
                      const SizedBox(height: 4),
                      Text('Manage platform revenue and restaurant plans', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _buildSummaryStats(),
              ],
            ),
            const SizedBox(height: 32),
            _buildFilters(),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: restaurantsAsync.when(
                  data: (restaurants) => _buildSubscriptionTable(context, restaurants),
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.platformAccent)),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStats() {
    return Row(
      children: [
        _buildStatSmall('Active Pro', '12', Colors.orange),
        const SizedBox(width: 24),
        _buildStatSmall('Total Monthly', '₹1.2L', AppColors.success),
      ],
    );
  }

  Widget _buildStatSmall(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: AppTextStyles.h3.copyWith(color: color)),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search, size: 20, color: AppColors.platformTextSecondary),
                const SizedBox(width: 8),
                Text('Search subscriptions...', style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Text('All Plans', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionTable(BuildContext context, List<dynamic> restaurants) {
    if (restaurants.isEmpty) return const Center(child: Text('No subscriptions found.'));

    return ScrollableAdminTable(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.divider),
        child: DataTable(
          columnSpacing: 60,
          headingRowColor: WidgetStateProperty.all(AppColors.platformBackground.withOpacity(0.5)),
          columns: [
            DataColumn(label: Text('Restaurant', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Plan', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Status', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Expiry Date', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Manage', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
          ],
          rows: restaurants.map((r) {
            final String plan = r['subscriptionPlan'] ?? 'LITE';
            final bool isPro = plan.toUpperCase() == 'PRO';
            
            String expiryText = 'Not Set';
            if (r['subscriptionExpiresAt'] != null) {
              try {
                final DateTime expDate = DateTime.parse(r['subscriptionExpiresAt'].toString());
                expiryText = '${expDate.day}/${expDate.month}/${expDate.year}';
              } catch (_) {}
            }

            return DataRow(cells: [
              DataCell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(r['name'] ?? 'Unnamed', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                  Text(r['ownerEmail'] ?? r['owner']?['email'] ?? '-', style: AppTextStyles.bodySmall),
                ],
              )),
              DataCell(_buildPlanBadge(plan)),
              DataCell(Text(isPro ? 'ACTIVE' : 'TRIAL', style: AppTextStyles.bodySmall.copyWith(
                color: isPro ? Colors.green[700] : Colors.blue[700],
                fontWeight: FontWeight.bold,
              ))),
              DataCell(Text(expiryText, style: AppTextStyles.bodyMedium)),
              DataCell(TextButton(
                onPressed: () => _showManageSubscription(r),
                child: Text('Options', style: TextStyle(color: AppColors.platformAccent, fontWeight: FontWeight.bold)),
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPlanBadge(String plan) {
    bool isPro = plan.toUpperCase() == 'PRO';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPro ? Colors.orange.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        plan,
        style: AppTextStyles.bodySmall.copyWith(
          color: isPro ? Colors.orange[800] : Colors.blue[800],
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  void _showManageSubscription(dynamic restaurant) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manage Subscription', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text('Update plan for ${restaurant['name']}', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 32),
            _buildActionItem(Icons.upgrade, 'Upgrade to Premium Pro', 'Unlock all features and priority support', Colors.orange),
            _buildActionItem(Icons.date_range, 'Extend Validity', 'Add 30 or 90 days to current plan', Colors.blue),
            _buildActionItem(Icons.cancel_outlined, 'Suspend Plan', 'Temporarily disable restaurant access', Colors.red),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String title, String subtitle, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      onTap: () => Navigator.pop(context),
    );
  }
}
