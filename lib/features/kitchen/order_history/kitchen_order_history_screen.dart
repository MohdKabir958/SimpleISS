import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/kitchen_provider.dart';
import '../../../core/theme/text_styles.dart';

class KitchenOrderHistoryScreen extends ConsumerWidget {
  const KitchenOrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(kitchenOrderHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(kitchenOrderHistoryProvider),
          ),
        ],
      ),
      body: historyAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('No historical orders.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final order = orders[index];
              return ListTile(
                title: Text('Order #${order.orderNumber}', style: AppTextStyles.h3),
                subtitle: Text('Status: ${order.status.toUpperCase()}'),
                trailing: Text(_formatItems(order.items), style: AppTextStyles.caption),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  String _formatItems(List<dynamic> items) {
    return items.map((i) => '${i.quantity}x ${i.itemName}').join(', ');
  }
}
