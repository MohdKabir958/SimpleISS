import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../table/table_management_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/constants/api_endpoints.dart';

class QRManagementScreen extends ConsumerWidget {
  const QRManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(adminTablesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Management'),
      ),
      body: tablesAsync.when(
        data: (tables) => _buildQRList(context, tables),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildQRList(BuildContext context, List<dynamic> tables) {
    if (tables.isEmpty) {
      return const Center(child: Text('No tables found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.qr_code, color: AppColors.primary),
            title: Text('Table ${table.tableNumber}', style: AppTextStyles.h3),
            subtitle: Text('ID: ${table.id}', style: AppTextStyles.caption),
            trailing: IconButton(
              icon: const Icon(Icons.download),
              onPressed: () => _downloadQR(context, table),
            ),
            onTap: () => _showQRDialog(context, table),
          ),
        );
      },
    );
  }

  void _showQRDialog(BuildContext context, dynamic table) {
    // Construct the absolute QR URL using helper
    final qrUrl = ApiEndpoints.imageUrl(table.qrCodeUrl ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('QR Code - Table ${table.tableNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (table.qrCodeUrl != null)
              Container(
                width: 250,
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.network(
                  qrUrl,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.error_outline, color: Colors.red, size: 48),
                  ),
                ),
              )
            else
              const Text('No QR code generated for this table.'),
            const SizedBox(height: 16),
            const Text(
              'Customers can scan this code to access the menu and place orders.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () => _downloadQR(context, table),
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  void _downloadQR(BuildContext context, dynamic table) {
    // TODO: Implement file saving logic or open in browser
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloading QR code...')),
    );
  }
}
