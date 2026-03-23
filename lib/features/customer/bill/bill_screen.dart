import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../welcome/customer_api.dart'; // We'll add requestBill to this
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/services/storage_service.dart';
import '../auth/customer_auth_provider.dart';

class CustomerBillScreen extends ConsumerStatefulWidget {
  final String slug;
  final String tableId;

  const CustomerBillScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  ConsumerState<CustomerBillScreen> createState() => _CustomerBillScreenState();
}

class _CustomerBillScreenState extends ConsumerState<CustomerBillScreen> {
  bool _isLoading = false;

  Future<void> _requestBill() async {
    setState(() => _isLoading = true);
    
    try {
      final storage = ref.read(storageServiceProvider);
      final sessionId = storage.getSessionId();
      
      if (sessionId == null) throw Exception('No active session found.');
      
      final api = ref.read(customerApiProvider);
      await api.requestBill(sessionId);
      
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => AlertDialog(
            title: const Text('Bill Requested'),
            content: const Text('Your waiter will be with you shortly with the bill. Thank you for dining with us!'),
            actions: [
              TextButton(
                onPressed: () {
                  // After requesting bill, we clear the session on device
                  // so the next customer can use the table.
                  storage.clearSessionId();
                  context.go('/'); 
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to request bill: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Bill'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.receipt_long, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              Text('Ready to leave?', style: AppTextStyles.h1, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(
                'Once you request the bill, no further changes can be made to your orders. Your waiter will bring the final bill to your table.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _requestBill,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Request Bill'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Not yet'),
              ),
              TextButton.icon(
                onPressed: () async {
                  await ref.read(customerAuthStateProvider.notifier).logout();
                  if (!context.mounted) return;
                  context.go('/');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
