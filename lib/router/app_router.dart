import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/services/storage_service.dart';
import '../features/admin/auth/auth_provider.dart';
import '../features/kitchen/auth/kitchen_auth_provider.dart';

import '../features/home/landing_screen.dart';
import '../features/home/qr_scanner_screen.dart';
import '../features/customer/welcome/welcome_screen.dart';
import '../features/customer/menu/menu_screen.dart';
import '../features/customer/cart/cart_screen.dart';
import '../features/customer/order/track_screen.dart';
import '../features/customer/order/order_history_screen.dart';
import '../features/customer/bill/bill_screen.dart';
import '../features/customer/auth/customer_auth_screen.dart';
import '../features/admin/auth/login_screen.dart';
import '../features/admin/dashboard/dashboard_screen.dart';
import '../features/admin/menu/menu_management_screen.dart';
import '../features/admin/menu/menu_item_form_screen.dart';
import '../features/admin/table/table_management_screen.dart';
import '../features/admin/qr/qr_management_screen.dart';
import '../features/admin/billing/billing_management_screen.dart';
import '../features/admin/orders/order_management_screen.dart';
import '../features/kitchen/auth/kitchen_login_screen.dart';
import '../features/kitchen/dashboard/kitchen_dashboard_screen.dart';
import '../../../shared/models/menu_item_model.dart';
import '../features/admin/reports/reports_screen.dart';
import '../features/admin/settings/settings_screen.dart';
import '../features/admin/staff/staff_management_screen.dart';
import '../features/kitchen/order_history/kitchen_order_history_screen.dart';
import '../features/super_admin/auth/super_admin_login_screen.dart';
import '../features/super_admin/dashboard/super_admin_dashboard_screen.dart';
import '../features/super_admin/restaurants/restaurant_management_screen.dart';
import '../features/super_admin/subscriptions/subscription_management_screen.dart';
import '../features/super_admin/analytics/super_admin_analytics_screen.dart';
import '../features/super_admin/users/user_management_screen.dart';
import '../features/super_admin/settings/super_admin_settings_screen.dart';
import '../features/super_admin/behavior/user_behavior_screen.dart';

/// Flutter web hash URLs look like `http://host/#/admin/login`. In that case
/// [Uri.path] is `/` and the real route is in [Uri.fragment]. Using only `path`
/// breaks auth redirects (everything looks like `/`) and lets protected routes
/// be treated as public.
String _effectiveLocationPath(GoRouterState state) {
  final uri = state.uri;
  final p = uri.path;
  if (p.isNotEmpty && p != '/') return p;
  final frag = uri.fragment;
  if (frag.isEmpty) return p;
  return frag.startsWith('/') ? frag : '/$frag';
}

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SimplISS Role Selection')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildRoleCard(
            context,
            'Customer',
            'Scan QR to Order',
            Icons.restaurant,
            Colors.orange,
            '/r/demo/t/11111111-1111-1111-1111-111111111111',
          ),
          const SizedBox(height: 16),
          _buildRoleCard(
            context,
            'Kitchen Staff',
            'Manage Prep Queue',
            Icons.kitchen,
            Colors.green,
            '/kitchen/login',
          ),
          const SizedBox(height: 16),
          _buildRoleCard(
            context,
            'Restaurant Admin',
            'Manage Menu & Tables',
            Icons.admin_panel_settings,
            Colors.blue,
            '/admin/login',
          ),
          const SizedBox(height: 16),
          _buildRoleCard(
            context,
            'Super Admin',
            'Manage All Restaurants',
            Icons.security,
            Colors.blueGrey,
            '/super-admin/login',
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String path,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        onTap: () => context.go(path),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (previous, next) => notifyListeners());
    _ref.listen(kitchenAuthStateProvider, (previous, next) => notifyListeners());
  }
}

final routerNotifierProvider = Provider((ref) => RouterNotifier(ref));

final routerProvider = Provider<GoRouter>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  final routerNotifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: routerNotifier,
    redirect: (context, state) {
      final token = storageService.getAccessToken()?.trim();
      final path = _effectiveLocationPath(state);

      // Define paths that don't require authentication
      final isLoginRoute = path == '/admin/login' ||
          path == '/kitchen/login' ||
          path == '/super-admin/login';
      final isCustomerRoute =
          path == '/' || path == '/scan' || path.startsWith('/r/');

      if (isLoginRoute || isCustomerRoute) {
        return null; // Allow unauthenticated access
      }

      // Protected routes - check for token
      if (token == null || token.isEmpty) {
        if (path.startsWith('/admin')) return '/admin/login';
        if (path.startsWith('/kitchen')) return '/kitchen/login';
        if (path.startsWith('/super-admin')) return '/super-admin/login';
        return '/';
      }

      return null; // Allow authenticated access
    },
    routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingScreen(),
    ),
    GoRoute(
      path: '/scan',
      builder: (context, state) => const QrScannerScreen(),
    ),
    // --- CUSTOMER ---
    GoRoute(
      path: '/customer/auth/:mode',
      builder: (context, state) {
        final mode = state.pathParameters['mode'] ?? 'login';
        return CustomerAuthScreen(
          isSignup: mode == 'signup',
        );
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerWelcomeScreen(slug: slug, tableId: tableId);
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId/auth/:mode',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        final mode = state.pathParameters['mode'] ?? 'login';
        return CustomerAuthScreen(
          slug: slug,
          tableId: tableId,
          isSignup: mode == 'signup',
        );
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId/menu',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerMenuScreen(slug: slug, tableId: tableId);
      },
    ),
    // ... other customer routes ...
    GoRoute(
      path: '/r/:slug/t/:tableId/cart',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerCartScreen(slug: slug, tableId: tableId);
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId/track',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerTrackScreen(slug: slug, tableId: tableId);
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId/history',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerOrderHistoryScreen(slug: slug, tableId: tableId);
      },
    ),
    GoRoute(
      path: '/r/:slug/t/:tableId/bill',
      builder: (context, state) {
        final slug = state.pathParameters['slug']!;
        final tableId = state.pathParameters['tableId']!;
        return CustomerBillScreen(slug: slug, tableId: tableId);
      },
    ),
    // --- SUPER ADMIN ---
    GoRoute(
      path: '/super-admin/login',
      builder: (context, state) => const SuperAdminLoginScreen(),
    ),
    GoRoute(
      path: '/super-admin/dashboard',
      builder: (context, state) => const SuperAdminDashboardScreen(),
    ),
    GoRoute(
      path: '/super-admin/restaurants',
      builder: (context, state) => const RestaurantManagementScreen(),
    ),
    GoRoute(
      path: '/super-admin/subscriptions',
      builder: (context, state) => const SubscriptionManagementScreen(),
    ),
    GoRoute(
      path: '/super-admin/users',
      builder: (context, state) => const UserManagementScreen(),
    ),
    GoRoute(
      path: '/super-admin/settings',
      builder: (context, state) => const SuperAdminSettingsScreen(),
    ),
    GoRoute(
      path: '/super-admin/analytics',
      builder: (context, state) => const SuperAdminAnalyticsScreen(),
    ),
    GoRoute(
      path: '/super-admin/behavior',
      builder: (context, state) => const UserBehaviorScreen(),
    ),
    // --- RESTAURANT ADMIN ---
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/admin/menu',
      builder: (context, state) => const MenuManagementScreen(),
    ),
    GoRoute(
      path: '/admin/menu/items/add',
      builder: (context, state) {
        final categoryId = state.extra as String?;
        return MenuItemFormScreen(categoryId: categoryId);
      },
    ),
    GoRoute(
      path: '/admin/menu/items/edit',
      builder: (context, state) {
        final item = state.extra as MenuItemModel;
        return MenuItemFormScreen(item: item);
      },
    ),
    GoRoute(
      path: '/admin/tables',
      builder: (context, state) => const TableManagementScreen(),
    ),
    GoRoute(
      path: '/admin/staff',
      builder: (context, state) => const StaffManagementScreen(),
    ),
    GoRoute(
      path: '/admin/qr',
      builder: (context, state) => const QRManagementScreen(),
    ),
    GoRoute(
      path: '/admin/orders',
      builder: (context, state) => const OrderManagementScreen(),
    ),
    GoRoute(
      path: '/admin/bills',
      builder: (context, state) => const BillingManagementScreen(),
    ),
    GoRoute(
      path: '/admin/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
    GoRoute(
      path: '/admin/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    // --- KITCHEN ---
    GoRoute(
      path: '/kitchen/login',
      builder: (context, state) => const KitchenLoginScreen(),
    ),
    GoRoute(
      path: '/kitchen/dashboard',
      builder: (context, state) => const KitchenDashboardScreen(),
    ),
    GoRoute(
      path: '/kitchen/history',
      builder: (context, state) => const KitchenOrderHistoryScreen(),
    ),
  ],
);
});
