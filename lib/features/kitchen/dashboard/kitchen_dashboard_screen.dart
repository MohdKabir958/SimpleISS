import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'kitchen_provider.dart';
import '../auth/kitchen_auth_provider.dart';
import '../../../core/theme/text_styles.dart';

class KitchenDashboardScreen extends ConsumerWidget {
  const KitchenDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(kitchenOrdersProvider);
    final kitchenAuth = ref.watch(kitchenAuthStateProvider);
    final restaurantName = kitchenAuth.value?['restaurant']?['name']?.toString() ?? 'Restaurant';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(kitchenOrdersProvider),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(kitchenAuthStateProvider.notifier).logout(),
          ),
        ],
      ),
      body: ordersAsync.when(
        data: (orders) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Welcome to Kitchen - $restaurantName',
                style: AppTextStyles.h3,
              ),
            ),
            Expanded(child: _buildOrderGrid(context, ref, orders)),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildOrderGrid(BuildContext context, WidgetRef ref, List<dynamic> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No active orders.'));
    }

    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 1;
    double childAspectRatio = 1.0;

    if (screenWidth > 1200) {
      crossAxisCount = 4;
      childAspectRatio = 0.8;
    } else if (screenWidth > 800) {
      crossAxisCount = 3;
      childAspectRatio = 0.75;
    } else if (screenWidth > 600) {
      crossAxisCount = 2;
      childAspectRatio = 0.85;
    } else {
      crossAxisCount = 1;
      childAspectRatio = 1.2; // Taller cards on mobile avoid extreme height crunching
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(context, ref, order);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, WidgetRef ref, dynamic order) {
    final status = order.status.toString().toUpperCase();
    return Card(
      elevation: 4,
      color: _getCardColor(order.status),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order.orderNumber}', style: AppTextStyles.h3),
                Text(status, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: order.items.length,
                itemBuilder: (context, i) {
                  final item = order.items[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: Text('${item.quantity}x ${item.itemName}', style: AppTextStyles.bodyMedium),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (status == 'PLACED') ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref.read(kitchenOrdersProvider.notifier).updateItemStatus(order.id, 'ACCEPTED');
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: ${e.toString()}')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text('ACCEPT'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showRejectDialog(context, ref, order.id),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('REJECT'),
                    ),
                  ),
                ] else if (status == 'ACCEPTED') ...[
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref.read(kitchenOrdersProvider.notifier).updateItemStatus(order.id, 'PREPARING');
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                      child: const Text('PREPARE'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showRejectDialog(context, ref, order.id),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('REJECT'),
                    ),
                  ),
                ]
                else if (status == 'PREPARING')
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref.read(kitchenOrdersProvider.notifier).updateItemStatus(order.id, 'READY');
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('READY'),
                    ),
                  )
                else if (status == 'READY')
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref.read(kitchenOrdersProvider.notifier).updateItemStatus(order.id, 'SERVED');
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: ${e.toString()}')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                      child: const Text('SERVED'),
                    ),
                  )
                else
                  const Expanded(
                    child: Center(
                      child: Text(
                        'NO ACTION',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRejectDialog(BuildContext context, WidgetRef ref, String orderId) async {
    final reasonController = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for rejection (e.g. Out of stock)',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reason is required')),
                );
                return;
              }
              ref.read(kitchenOrdersProvider.notifier).updateItemStatus(
                orderId, 'REJECTED', reason: reasonController.text.trim()
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Color? _getCardColor(String status) {
    switch (status) {
      case 'ACCEPTED': 
      case 'PLACED': return Colors.white;
      case 'PREPARING': return Colors.purple.withAlpha(25);
      case 'READY': return Colors.green.withAlpha(25);
      default: return Colors.white;
    }
  }
}
