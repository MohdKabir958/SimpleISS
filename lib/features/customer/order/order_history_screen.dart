import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../welcome/customer_api.dart';
import '../cart/cart_provider.dart';
import '../../../shared/models/order_model.dart';
import '../../../core/theme/text_styles.dart';

final customerOrderHistoryProvider = FutureProvider<List<OrderModel>>((ref) async {
  return ref.watch(customerApiProvider).getCustomerOrderHistory();
});

class CustomerOrderHistoryScreen extends ConsumerWidget {
  final String slug;
  final String tableId;
  const CustomerOrderHistoryScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(customerOrderHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Your Order History')),
      body: historyAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('No previous orders found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order ${order.orderNumber}', style: AppTextStyles.h4),
                          Text(order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final i in order.items)
                        Text('${i.quantity}x ${i.itemName}', style: AppTextStyles.bodyMedium),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(cartProvider.notifier).setCartFromOrderItems(order.items);
                            context.go('/r/$slug/t/$tableId/cart');
                          },
                          child: const Text('Order Again'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

