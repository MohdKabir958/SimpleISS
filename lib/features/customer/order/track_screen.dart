import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/socket_service.dart';

import 'track_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/widgets/error_widget.dart';
import '../auth/customer_auth_provider.dart';

class CustomerTrackScreen extends ConsumerStatefulWidget {
  final String slug;
  final String tableId;

  const CustomerTrackScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  ConsumerState<CustomerTrackScreen> createState() => _CustomerTrackScreenState();
}

class _CustomerTrackScreenState extends ConsumerState<CustomerTrackScreen> {

  @override
  void initState() {
    super.initState();
    _connectWebSocket();
  }

  void _connectWebSocket() {
    final storage = ref.read(storageServiceProvider);
    final sessionId = storage.getSessionId();
    
    if (sessionId == null) return;
    
    final socketSvc = ref.read(socketServiceProvider);
    socketSvc.connectCustomer(sessionId);

    socketSvc.customerEvents.listen((decoded) {
      if (decoded['event'] == 'status_update') {
        final data = decoded['data'];
        ref.read(orderTrackProvider.notifier).updateOrderStatus(data['orderId'], data['status']);
      } else if (decoded['event'] == 'order_ready') {
        final data = decoded['data'];
        ref.read(orderTrackProvider.notifier).updateOrderStatus(data['orderId'], 'READY');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order ${data['orderNumber']} is ready!'),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    // We don't necessarily close the socket here as it's globally managed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(orderTrackProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Orders'),
        actions: [
          IconButton(
            tooltip: 'Order history',
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/r/${widget.slug}/t/${widget.tableId}/history'),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(customerAuthStateProvider.notifier).logout();
              if (context.mounted) {
                context.go('/');
              }
            },
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, _) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(orderTrackProvider),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return Center(child: Text('No active orders found.', style: AppTextStyles.h3));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order ${order.orderNumber}', style: AppTextStyles.h3),
                          _buildStatusBadge(order.status),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildOrderProgress(order.status),
                      const SizedBox(height: 16),
                      ...order.items.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item.quantity}x ${item.itemName}', style: AppTextStyles.bodyMedium),
                            Text('\$${(item.itemPrice * item.quantity).toStringAsFixed(2)}', style: AppTextStyles.bodyMedium),
                          ],
                        ),
                      )),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: AppTextStyles.h4),
                          Text('\$${order.totalAmount.toStringAsFixed(2)}', style: AppTextStyles.price),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 10, offset: const Offset(0, -5)),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () {
               context.push('/r/${widget.slug}/t/${widget.tableId}/bill');
            },
            icon: const Icon(Icons.receipt),
            label: const Text('Request Bill'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'PLACED': color = AppColors.info; break;
      case 'ACCEPTED': color = AppColors.primaryLight; break;
      case 'PREPARING': color = AppColors.warning; break;
      case 'READY': color = AppColors.success; break;
      case 'SERVED': color = AppColors.secondaryLight; break;
      default: color = AppColors.textDisabled;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildOrderProgress(String status) {
    final normalized = status.toUpperCase();

    int stepIndex;
    if (['PLACED', 'ACCEPTED'].contains(normalized)) {
      stepIndex = 0;
    } else if (['PREPARING', 'READY'].contains(normalized)) {
      stepIndex = 1;
    } else if (['SERVED', 'COMPLETED'].contains(normalized)) {
      stepIndex = 2;
    } else {
      stepIndex = -1;
    }

    final isFailed = ['REJECTED', 'CANCELLED'].contains(normalized);
    final steps = ['Order Received', 'Preparing', 'Served'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(steps.length, (index) {
            final done = stepIndex >= index && !isFailed;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == steps.length - 1 ? 0 : 8),
                height: 6,
                decoration: BoxDecoration(
                  color: done ? AppColors.success : AppColors.divider,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(steps.length, (index) {
            final done = stepIndex >= index && !isFailed;
            return Expanded(
              child: Text(
                steps[index],
                style: AppTextStyles.caption.copyWith(
                  color: done ? AppColors.success : AppColors.textSecondary,
                  fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            );
          }),
        ),
        if (isFailed)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'This order was ${normalized.toLowerCase()}.',
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
