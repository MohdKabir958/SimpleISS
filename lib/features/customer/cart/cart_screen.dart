import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'cart_provider.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/services/storage_service.dart';
import '../welcome/customer_api.dart';

class CustomerCartScreen extends ConsumerWidget {
  final String slug;
  final String tableId;

  const CustomerCartScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).totalAmount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.shopping_cart_outlined, size: 64, color: AppColors.textDisabled),
                   const SizedBox(height: 16),
                  Text('Your cart is empty', style: AppTextStyles.h2),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.itemName, style: AppTextStyles.h4),
                                if (item.notes != null && item.notes!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text('Notes: ${item.notes}', style: AppTextStyles.caption),
                                  ),
                                const SizedBox(height: 8),
                                Text('\$${item.itemPrice.toStringAsFixed(2)}', style: AppTextStyles.bodyMedium),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                color: AppColors.primary,
                                onPressed: () {
                                  ref.read(cartProvider.notifier).updateQuantity(item.id, item.quantity - 1);
                                },
                              ),
                              Text('${item.quantity}', style: AppTextStyles.h3),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                color: AppColors.primary,
                                onPressed: () {
                                  ref.read(cartProvider.notifier).updateQuantity(item.id, item.quantity + 1);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Text('\$${(item.itemPrice * item.quantity).toStringAsFixed(2)}', style: AppTextStyles.price),
                        ],
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10, offset: const Offset(0, -5)),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Amount:', style: AppTextStyles.h3),
                            Text('\$${total.toStringAsFixed(2)}', style: AppTextStyles.h2.copyWith(color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _placeOrder(context, ref),
                          child: const Text('Place Order'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _placeOrder(BuildContext context, WidgetRef ref) async {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );

      final storage = ref.read(storageServiceProvider);
      final sessionId = storage.getSessionId();
      
      if (sessionId == null) {
        throw Exception('No active session found.');
      }

      final total = ref.read(cartProvider.notifier).totalAmount;
      final api = ref.read(customerApiProvider);
      
      final idempotencyKey = '${DateTime.now().millisecondsSinceEpoch}_$sessionId';

      await api.placeOrder(sessionId, cartItems, total, idempotencyKey);

      // Clear cart
      ref.read(cartProvider.notifier).clearCart();

      if (context.mounted) {
        Navigator.pop(context); // Close loader
        // Navigate to track screen
        context.pushReplacement('/r/$slug/t/$tableId/track');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loader
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: ${e.toString()}')),
        );
      }
    }
  }
}
