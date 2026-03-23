import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'table_management_provider.dart';
import 'table_management_api.dart';
import '../../../shared/models/table_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class TableManagementScreen extends ConsumerWidget {
  const TableManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tablesAsync = ref.watch(adminTablesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Table Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddTableDialog(context, ref),
          ),
        ],
      ),
      body: tablesAsync.when(
        data: (tables) => _buildTableGrid(context, ref, tables),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) {
          final message = e is DioException
              ? (e.response?.data is Map<String, dynamic>
                  ? (e.response?.data as Map<String, dynamic>)['message']?.toString()
                  : null)
              : null;
          return Center(
            child: Text(
              message ?? 'Error loading tables.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTableGrid(BuildContext context, WidgetRef ref, List<TableModel> tables) {
    if (tables.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.table_bar, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No tables configured.'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _showAddTableDialog(context, ref),
              child: const Text('Add Your First Table'),
            ),
          ],
        ),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1200 ? 4 : width > 800 ? 3 : 2;

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        // Make cards shorter so buttons aren't pushed into huge empty space.
        childAspectRatio: 1.05,
      ),
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return _buildTableCard(context, ref, table);
      },
    );
  }

  Widget _buildTableCard(BuildContext context, WidgetRef ref, TableModel table) {
    return Card(
      color: table.isActive ? Colors.white : Colors.grey[200],
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Table', style: AppTextStyles.caption),
            const SizedBox(height: 4),
            Text('${table.tableNumber}', style: AppTextStyles.h1.copyWith(color: AppColors.primary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.people, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${table.capacity} Seats', style: AppTextStyles.bodyMedium),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                IconButton(
                  tooltip: 'Download QR',
                  icon: const Icon(Icons.qr_code_2, color: AppColors.primary),
                  onPressed: () => _downloadQr(context, ref, table),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showEditTableDialog(context, ref, table),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDeleteTable(context, ref, table),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadQr(BuildContext context, WidgetRef ref, TableModel table) async {
    try {
      final bytes = await ref.read(tableManagementApiProvider).downloadTableQrPng(table.id);
      await FileSaver.instance.saveFile(
        name: 'table_${table.tableNumber}_qr',
        bytes: bytes,
        fileExtension: 'png',
        mimeType: MimeType.png,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR code saved. Customers scan it to open the menu for this table.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showAddTableDialog(BuildContext context, WidgetRef ref) {
    final numberController = TextEditingController();
    final capacityController = TextEditingController(text: '4');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Table'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: numberController,
              decoration: const InputDecoration(labelText: 'Table Number *'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: capacityController,
              decoration: const InputDecoration(labelText: 'Capacity (Seats) *'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final number = int.tryParse(numberController.text);
              final capacity = int.tryParse(capacityController.text);
              if (number != null && capacity != null && capacity > 0) {
                Navigator.pop(context);
                try {
                  await ref.read(adminTablesProvider.notifier).addTable(number, capacity);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Table added. Use Download QR on the card to save the code.')),
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add table: $e'), backgroundColor: AppColors.error),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditTableDialog(BuildContext context, WidgetRef ref, TableModel table) {
    final numberController = TextEditingController(text: '${table.tableNumber}');
    final capacityController = TextEditingController(text: '${table.capacity}');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Table'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: numberController,
              decoration: const InputDecoration(labelText: 'Table Number *'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: capacityController,
              decoration: const InputDecoration(labelText: 'Capacity *'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final number = int.tryParse(numberController.text);
              final capacity = int.tryParse(capacityController.text);
              if (number != null && capacity != null && capacity > 0) {
                Navigator.pop(context);
                try {
                  await ref.read(adminTablesProvider.notifier).updateTable(
                    table.id,
                    tableNumber: number,
                    capacity: capacity,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Table updated.')),
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update table: $e'), backgroundColor: AppColors.error),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteTable(BuildContext context, WidgetRef ref, TableModel table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Table'),
        content: Text('Delete table number ${table.tableNumber}? You can generate a new QR after re-adding.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(adminTablesProvider.notifier).deleteTable(table.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Table deleted.')),
                  );
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to delete table: $e'), backgroundColor: AppColors.error),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
