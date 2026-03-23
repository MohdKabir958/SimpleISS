import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'order_management_provider.dart';
import '../../../shared/models/order_model.dart';
import '../../../core/theme/text_styles.dart';

class OrderManagementScreen extends ConsumerWidget {
  const OrderManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(adminOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(adminOrdersProvider),
          ),
        ],
      ),
      body: ordersAsync.when(
        data: (orders) => _buildOrderList(context, ref, orders),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, WidgetRef ref, List<OrderModel> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('No orders found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text('Order #${order.orderNumber}', style: AppTextStyles.h3),
            subtitle: Text('Status: ${order.status.toUpperCase()}', 
              style: TextStyle(color: _getStatusColor(order.status), fontWeight: FontWeight.bold)),
            trailing: _buildStatusActions(context, ref, order),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Items:', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.quantity}x ${item.itemName}'),
                          Text('₹${(item.itemPrice * item.quantity).toStringAsFixed(2)}'),
                        ],
                      ),
                    )),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('₹${order.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h3),
                      ],
                    ),
                    if (order.notes != null) ...[
                      const SizedBox(height: 8),
                      Text('Notes: ${order.notes}', style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusActions(BuildContext context, WidgetRef ref, OrderModel order) {
    if (order.status == 'pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green),
            onPressed: () => ref.read(adminOrdersProvider.notifier).updateStatus(order.id, 'accepted'),
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () => _confirmRejectOrder(context, ref, order),
          ),
        ],
      );
    }
    
    // For other statuses, maybe just a simple text or specific actions
    return Text(order.status.toUpperCase(), style: AppTextStyles.caption);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'accepted': return Colors.blue;
      case 'preparing': return Colors.purple;
      case 'ready': return Colors.green;
      case 'served': return Colors.teal;
      case 'completed': return Colors.grey;
      case 'rejected': return Colors.red;
      default: return Colors.black;
    }
  }

  void _confirmRejectOrder(BuildContext context, WidgetRef ref, OrderModel order) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Reason for rejection'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(adminOrdersProvider.notifier).updateStatus(order.id, 'rejected');
              Navigator.pop(context);
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
