import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'customer_api.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/services/storage_service.dart';

// Provides the menu data.
final welcomeMenuProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, ({String slug, String tableId})>((ref, args) async {
  final api = ref.watch(customerApiProvider);
  return api.getPublicMenu(args.slug, args.tableId);
});

class CustomerWelcomeScreen extends ConsumerWidget {
  final String slug;
  final String tableId;

  const CustomerWelcomeScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(welcomeMenuProvider((slug: slug, tableId: tableId)));

    return Scaffold(
      body: menuAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                Text('Could not load restaurant', style: AppTextStyles.h2),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => ref.invalidate(welcomeMenuProvider),
                  child: const Text('Retry'),
                )
              ],
            ),
          ),
        ),
        data: (data) {
          final restaurant = data['data']['restaurant'];
          final logo = restaurant['logo'];
          final name = restaurant['name'];
          final tableNumber = data['data']['table']['tableNumber'];

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (logo != null && logo.toString().isNotEmpty)
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: AppColors.border),
                          image: DecorationImage(
                            image: NetworkImage(logo),
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withAlpha(25),
                        ),
                        child: const Center(
                          child: Icon(Icons.restaurant, size: 48, color: AppColors.primary),
                        ),
                      ),
                    
                    const SizedBox(height: 32),
                    
                    Text(
                      'Welcome to',
                      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: AppTextStyles.h1,
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withAlpha(12),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.table_restaurant, color: AppColors.textSecondary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Table $tableNumber',
                            style: AppTextStyles.h3,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 48),
                    
                    ElevatedButton(
                      onPressed: () => _handleStartOrdering(context, ref),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: Text(
                        'View Menu & Order',
                        style: AppTextStyles.button.copyWith(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleStartOrdering(BuildContext context, WidgetRef ref) async {
    try {
      final storage = ref.read(storageServiceProvider);
      final customerToken = storage.getCustomerAccessToken();
      if (customerToken == null || customerToken.trim().isEmpty) {
        if (context.mounted) {
          context.push('/r/$slug/t/$tableId/auth/login');
        }
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );

      final existingSessionId = storage.getSessionId();
      
      final api = ref.read(customerApiProvider);
      final session = await api.createOrResumeSession(slug, tableId, existingSessionId);
      
      await storage.saveSessionId(session.id);
      
      if (context.mounted) {
        Navigator.pop(context); // Close loader
        context.go('/r/$slug/t/$tableId/menu');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loader
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start session: ${e.toString()}')),
        );
      }
    }
  }
}
