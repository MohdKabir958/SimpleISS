import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../customer/auth/customer_auth_provider.dart';

/// Customer-first landing: Scan to order, with staff logins in a subtle side menu.
class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAuth = ref.watch(customerAuthStateProvider);
    final isCustomerLoggedIn =
        customerAuth is AsyncData<Map<String, dynamic>?> && customerAuth.value != null;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    _buildLogo(context),
                    const SizedBox(height: 28),
                    Text(
                      'Scan to order at your table',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    if (!isCustomerLoggedIn) ...[
                      _buildCustomerAuthButtons(context),
                      const SizedBox(height: 16),
                    ],
                    _buildScanButton(context, isCustomerLoggedIn: isCustomerLoggedIn),
                    const SizedBox(height: 24),
                    _buildManualLink(context),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
            // Staff login — top-right menu
            Positioned(
              top: 8,
              right: 8,
              child: _StaffMenu(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          'assets/images/simpliss_logo.jpg',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Padding(
            padding: const EdgeInsets.all(24.0),
            child: Icon(
              Icons.restaurant_rounded,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanButton(BuildContext context, {required bool isCustomerLoggedIn}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => context.push('/scan'),
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 28),
        label: Text(isCustomerLoggedIn ? 'Scan table QR code' : 'Login/Signup then scan QR'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          textStyle: AppTextStyles.button.copyWith(fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildCustomerAuthButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => context.go('/customer/auth/login'),
            child: const Text('Customer Login'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => context.go('/customer/auth/signup'),
            child: const Text('Customer Signup'),
          ),
        ),
      ],
    );
  }

  Widget _buildManualLink(BuildContext context) {
    return TextButton(
      onPressed: () => _showManualEntry(context),
      child: Text(
        'Have a link? Enter here',
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.primary,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  void _showManualEntry(BuildContext context) {
    final slugCtrl = TextEditingController();
    final tableIdCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter table link'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: slugCtrl,
              decoration: const InputDecoration(
                labelText: 'Restaurant slug (e.g. demo)',
                hintText: 'demo',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tableIdCtrl,
              decoration: const InputDecoration(
                labelText: 'Table ID',
                hintText: 'table uuid or demo',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final slug = slugCtrl.text.trim();
              final tableId = tableIdCtrl.text.trim();
              Navigator.pop(ctx);
              if (slug.isNotEmpty && tableId.isNotEmpty) {
                context.go('/r/$slug/t/$tableId');
              }
            },
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }
}

class _StaffMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      icon: Icon(
        Icons.menu_rounded,
        color: AppColors.textSecondary,
        size: 28,
      ),
      onSelected: (value) {
        switch (value) {
          case 'admin':
            context.go('/admin/login');
            break;
          case 'kitchen':
            context.go('/kitchen/login');
            break;
          case 'super_admin':
            context.go('/super-admin/login');
            break;
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'admin',
          child: ListTile(
            leading: Icon(Icons.admin_panel_settings_outlined, color: AppColors.primary),
            title: Text('Restaurant Admin'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'kitchen',
          child: ListTile(
            leading: Icon(Icons.kitchen_outlined, color: AppColors.success),
            title: Text('Kitchen Login'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuItem(
          value: 'super_admin',
          child: ListTile(
            leading: Icon(Icons.security_outlined, color: AppColors.platformAccent),
            title: Text('Super Admin'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
