import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import 'dashboard_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context, ref),
          ),
        ],
      ),
      body: authState.when(
        data: (user) => _buildDashboard(context, ref, user, statsAsync),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, WidgetRef ref, dynamic user, AsyncValue<Map<String, dynamic>> statsAsync) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(dashboardStatsProvider.future),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(
            'Welcome back, ${user?['name'] ?? 'Admin'}!',
            style: AppTextStyles.h2,
          ),
          const SizedBox(height: 24),
          
          // Stats Row
          statsAsync.when(
            data: (stats) => GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard('Today\'s Orders', '${stats['todayOrders']}', Icons.shopping_bag, AppColors.primary),
                _buildStatCard('Today\'s Revenue', '₹${stats['todayRevenue']}', Icons.currency_rupee, Colors.green),
                _buildStatCard('Tables', '${stats['totalTables'] ?? stats['activeSessions'] ?? 0}', Icons.table_bar, Colors.orange),
                _buildStatCard('Pending Orders', '${stats['pendingOrders']}', Icons.timer, Colors.red),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading stats: $e'),
          ),
          
          const SizedBox(height: 32),
          Text('Quick Actions', style: AppTextStyles.h3),
          const SizedBox(height: 16),
          
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 2.5,
            children: [
              _buildActionCard(context, 'Menu Mgmt', Icons.restaurant_menu, () => context.push('/admin/menu')),
              _buildActionCard(context, 'Table Mgmt', Icons.grid_view, () => context.push('/admin/tables')),
              _buildActionCard(context, 'Kitchen staff', Icons.kitchen, () => context.push('/admin/staff')),
              _buildActionCard(context, 'Orders', Icons.list_alt, () => context.push('/admin/orders')),
              _buildActionCard(context, 'Bills', Icons.receipt_long, () => context.push('/admin/bills')),
              _buildActionCard(context, 'Settings', Icons.settings_outlined, () => context.push('/admin/settings')),
            ],
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.h3),
            Text(title, style: AppTextStyles.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        color: AppColors.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authStateProvider.notifier).logout();
      if (context.mounted) {
        context.go('/admin/login');
      }
    }
  }
}
