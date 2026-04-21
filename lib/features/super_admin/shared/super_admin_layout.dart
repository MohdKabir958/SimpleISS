import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../admin/auth/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class SuperAdminLayout extends ConsumerWidget {
  final Widget child;
  final String currentPath;

  const SuperAdminLayout({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: AppColors.platformBackground,
      drawer: isMobile ? _Sidebar(currentPath: currentPath) : null,
      body: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(ref: ref, isMobile: true),
                Expanded(
                  child: ClipRect(child: child),
                ),
              ],
            )
          : Row(
              children: [
                _Sidebar(currentPath: currentPath),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(ref: ref, isMobile: false),
                      Expanded(
                        child: ClipRect(child: child),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String currentPath;

  const _Sidebar({required this.currentPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppColors.platformSidebar,
        border: Border(right: BorderSide(color: AppColors.border.withOpacity(0.5))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.platformAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant_menu, color: AppColors.platformAccent, size: 24),
                ),
                const SizedBox(width: 12),
                Text('SimplISS', style: AppTextStyles.h3.copyWith(color: AppColors.platformAccent)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Text('Platform', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
          ),
          _SidebarItem(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            path: '/super-admin/dashboard',
            isActive: currentPath == '/super-admin/dashboard',
          ),
          _SidebarItem(
            icon: Icons.business_outlined,
            label: 'Restaurants',
            path: '/super-admin/restaurants',
            isActive: currentPath == '/super-admin/restaurants',
          ),
          _SidebarItem(
            icon: Icons.subscriptions_outlined,
            label: 'Subscriptions',
            path: '/super-admin/subscriptions',
            isActive: currentPath == '/super-admin/subscriptions',
          ),
          _SidebarItem(
            icon: Icons.analytics_outlined,
            label: 'Analytics',
            path: '/super-admin/analytics',
            isActive: currentPath == '/super-admin/analytics',
          ),
          _SidebarItem(
            icon: Icons.psychology_alt_outlined,
            label: 'User Behaviour',
            path: '/super-admin/behavior',
            isActive: currentPath == '/super-admin/behavior',
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Text('Settings', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
          ),
          _SidebarItem(
            icon: Icons.people_outline,
            label: 'Users',
            path: '/super-admin/users',
            isActive: currentPath == '/super-admin/users',
          ),
          _SidebarItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            path: '/super-admin/settings',
            isActive: currentPath == '/super-admin/settings',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String path;
  final bool isActive;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.path,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
      child: InkWell(
        onTap: () => context.go(path),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.platformAccent.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive ? AppColors.platformAccent : AppColors.platformTextSecondary,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? AppColors.platformAccent : AppColors.platformTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final WidgetRef ref;
  final bool isMobile;
  const _TopBar({required this.ref, this.isMobile = false});

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to exit the Super Admin panel?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authStateProvider.notifier).logout();
      if (context.mounted) {
        context.go('/super-admin/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border.withOpacity(0.5))),
      ),
      child: Row(
        children: [
          if (isMobile)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: IconButton(
                icon: const Icon(Icons.menu, color: AppColors.platformTextSecondary),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          if (isMobile) const Spacer()
          else Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: AppTextStyles.bodySmall,
                prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.platformTextSecondary),
                filled: true,
                fillColor: AppColors.platformBackground,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (!isMobile) const SizedBox(width: 24),
          if (isMobile)
            IconButton(
              icon: const Icon(Icons.search, color: AppColors.platformTextSecondary),
              onPressed: () {},
            ),
          IconButton(
            icon: const Badge(
              child: Icon(Icons.notifications_none, color: AppColors.platformTextSecondary),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => _handleLogout(context),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.platformAccent,
              child: Text('S', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
