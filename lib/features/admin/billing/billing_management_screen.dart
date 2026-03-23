import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'billing_management_provider.dart';
import '../../../shared/models/session_model.dart';
import '../../../core/theme/text_styles.dart';

class BillingManagementScreen extends ConsumerWidget {
  const BillingManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(activeSessionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(activeSessionsProvider),
          ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) => _buildSessionList(context, ref, sessions),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildSessionList(BuildContext context, WidgetRef ref, List<SessionModel> sessions) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No active sessions found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        final totalAmount = session.orders.fold<double>(0, (sum, order) => sum + order.totalAmount);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text('Table ${session.table?.tableNumber ?? session.tableId}', style: AppTextStyles.h3),
            subtitle: Text('Status: ${session.status.toUpperCase()}', 
              style: TextStyle(color: _getStatusColor(session.status), fontWeight: FontWeight.bold)),
            trailing: Text('₹${totalAmount.toStringAsFixed(2)}', style: AppTextStyles.h3),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Orders:', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...session.orders.map((order) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order #${order.orderNumber} (${order.status})'),
                          Text('₹${order.totalAmount.toStringAsFixed(2)}'),
                        ],
                      ),
                    )),
                    const Divider(),
                    if (session.status == 'bill_requested')
                      _buildBillingActions(context, ref, session)
                    else
                      Text('Waiting for customer to request bill...', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBillingActions(BuildContext context, WidgetRef ref, SessionModel session) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Confirm Cash'),
              onPressed: () => ref.read(activeSessionsProvider.notifier).confirmPayment(session.id, 'CASH'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Confirm UPI'),
              onPressed: () => ref.read(activeSessionsProvider.notifier).confirmPayment(session.id, 'UPI'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _confirmCloseSession(context, ref, session),
          child: const Text('Close Session Manually'),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active': return Colors.blue;
      case 'bill_requested': return Colors.orange;
      case 'completed': return Colors.green;
      default: return Colors.black;
    }
  }

  void _confirmCloseSession(BuildContext context, WidgetRef ref, SessionModel session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Session'),
        content: const Text('Are you sure you want to close this session? Ensure payment is received.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(activeSessionsProvider.notifier).closeSession(session.id, 'MANUAL');
              Navigator.pop(context);
            },
            child: const Text('Close Session', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
