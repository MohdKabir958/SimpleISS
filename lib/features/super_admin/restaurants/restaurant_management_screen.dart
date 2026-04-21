import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/super_admin_provider.dart';
import '../super_admin_api.dart';
import '../shared/super_admin_layout.dart';
import '../shared/scrollable_admin_table.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class RestaurantManagementScreen extends ConsumerStatefulWidget {
  const RestaurantManagementScreen({super.key});

  @override
  ConsumerState<RestaurantManagementScreen> createState() => _RestaurantManagementScreenState();
}

class _RestaurantManagementScreenState extends ConsumerState<RestaurantManagementScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All Status';

  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(allRestaurantsProvider);

    return SuperAdminLayout(
      currentPath: '/super-admin/restaurants',
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start, // Align to top when text wraps
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Restaurants', style: AppTextStyles.h2),
                      const SizedBox(height: 4),
                      Text('Manage and monitor all restaurants on the platform', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _showAddRestaurantDialog(context),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Add Restaurant'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.platformAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildFilters(),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: AppColors.platformCardShadow, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: restaurantsAsync.when(
                  data: (restaurants) {
                    final filtered = restaurants.where((r) {
                      final nameMatch = (r['name'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase());
                      final statusMatch = _statusFilter == 'All Status' || 
                                        (_statusFilter == 'Active' && r['isActive'] == true) ||
                                        (_statusFilter == 'Inactive' && r['isActive'] == false);
                      return nameMatch && statusMatch;
                    }).toList();
                    return _buildRestaurantTable(context, filtered);
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.platformAccent)),
                  error: (e, _) => Center(child: Text('Error: $e')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search, size: 20, color: AppColors.platformTextSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Search restaurants...',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        _buildFilterMenu(),
      ],
    );
  }

  Widget _buildFilterMenu() {
    return PopupMenuButton<String>(
      onSelected: (v) => setState(() => _statusFilter = v),
      itemBuilder: (context) => ['All Status', 'Active', 'Inactive'].map((s) => PopupMenuItem(value: s, child: Text(s))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Text(_statusFilter, style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantTable(BuildContext context, List<dynamic> restaurants) {
    if (restaurants.isEmpty) return const Center(child: Text('No restaurants found.'));

    return ScrollableAdminTable(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.divider),
        child: DataTable(
          columnSpacing: 40,
          headingRowColor: WidgetStateProperty.all(AppColors.platformBackground.withOpacity(0.5)),
          columns: [
            DataColumn(label: Text('Restaurant', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Owner', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Details', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Plan', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Status', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
          ],
          rows: restaurants.map((r) {
            final nameStr = r['name']?.toString() ?? '';
            final initial = nameStr.isNotEmpty ? nameStr[0].toUpperCase() : 'R';
            return DataRow(cells: [
              DataCell(Row(
                children: [
                  CircleAvatar(radius: 16, backgroundColor: AppColors.platformAccent.withOpacity(0.1), 
                    child: Text(initial, style: AppTextStyles.bodySmall.copyWith(color: AppColors.platformAccent, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(r['name'] ?? 'Unnamed', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      Text(r['slug'] ?? '-', style: AppTextStyles.bodySmall),
                    ],
                  ),
                ],
              )),
              DataCell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(r['owner']?['name'] ?? 'N/A', style: AppTextStyles.bodyMedium),
                  Text(r['owner']?['email'] ?? '-', style: AppTextStyles.bodySmall),
                ],
              )),
              DataCell(Text('${r['_count']?['tables'] ?? 0} Tables • ${r['_count']?['orders'] ?? 0} Orders', style: AppTextStyles.bodySmall)),
              DataCell(_buildPlanBadge(r['subscriptionPlan'] ?? 'Basic')),
              DataCell(_buildStatusBadge(r['isActive'] == true)),
              DataCell(Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _showEditRestaurantDialog(context, r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.toggle_on_outlined, size: 20, color: AppColors.platformAccent),
                    onPressed: () => _toggleRestaurantStatus(context, r),
                    tooltip: r['isActive'] == true ? 'Deactivate' : 'Activate',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                    onPressed: () => _confirmDeleteRestaurant(context, r),
                  ),
                ],
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'active' : 'inactive',
        style: AppTextStyles.bodySmall.copyWith(
          color: isActive ? Colors.green[700] : Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildPlanBadge(String plan) {
    bool isPro = plan.toUpperCase() == 'PRO';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPro ? Colors.orange.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isPro ? Colors.orange.withOpacity(0.3) : Colors.blue.withOpacity(0.3)),
      ),
      child: Text(
        plan,
        style: AppTextStyles.bodySmall.copyWith(
          color: isPro ? Colors.orange[800] : Colors.blue[800],
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  void _showAddRestaurantDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final openingCtrl = TextEditingController(text: '09:00');
    final closingCtrl = TextEditingController(text: '23:00');
    final prefixCtrl = TextEditingController(text: 'ORD');
    bool isSubmitting = false;
    String? loadingError;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add New Restaurant'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Restaurant Name *')),
                    const SizedBox(height: 12),
                    TextField(controller: slugCtrl, decoration: const InputDecoration(labelText: 'Slug (e.g. my-cafe) *')),
                    const SizedBox(height: 12),
                    TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Address *')),
                    const SizedBox(height: 12),
                    TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone *')),
                    const SizedBox(height: 12),
                    TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email (optional)')),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: openingCtrl, decoration: const InputDecoration(labelText: 'Opening (HH:MM)'))),
                        const SizedBox(width: 12),
                        Expanded(child: TextField(controller: closingCtrl, decoration: const InputDecoration(labelText: 'Closing (HH:MM)'))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: prefixCtrl, decoration: const InputDecoration(labelText: 'Order prefix (e.g. ORD)')),
                    if (loadingError != null) ...[
                      const SizedBox(height: 12),
                      Text(loadingError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final name = nameCtrl.text.trim();
                        final slug = slugCtrl.text.trim().toLowerCase().replaceAll(' ', '-');
                        final address = addressCtrl.text.trim();
                        final phone = phoneCtrl.text.trim();
                        final email = emailCtrl.text.trim();
                        if (name.isEmpty || slug.isEmpty || address.isEmpty || phone.isEmpty) {
                          setDialogState(() => loadingError = 'Name, slug, address and phone are required.');
                          return;
                        }
                        setDialogState(() {
                          isSubmitting = true;
                          loadingError = null;
                        });
                        try {
                          await ref.read(superAdminApiProvider).createRestaurant({
                            'name': name,
                            'slug': slug,
                            'address': address,
                            'phone': phone,
                            if (email.isNotEmpty) 'email': email,
                            'openingTime': openingCtrl.text.trim().isNotEmpty ? openingCtrl.text.trim() : '09:00',
                            'closingTime': closingCtrl.text.trim().isNotEmpty ? closingCtrl.text.trim() : '23:00',
                            'orderPrefix': prefixCtrl.text.trim().isNotEmpty ? prefixCtrl.text.trim().toUpperCase() : 'ORD',
                          });
                          if (dialogContext.mounted) Navigator.pop(dialogContext);
                          ref.invalidate(allRestaurantsProvider);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restaurant created.')));
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            loadingError = e.toString().replaceFirst('DioException [bad response]: ', '');
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.platformAccent),
                child: isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditRestaurantDialog(BuildContext context, Map<String, dynamic> r) {
    final id = r['id'] as String?;
    if (id == null) return;
    bool isSubmitting = false;
    String? loadingError;
    final nameCtrl = TextEditingController(text: r['name']?.toString() ?? '');
    final slugCtrl = TextEditingController(text: r['slug']?.toString() ?? '');
    final addressCtrl = TextEditingController(text: r['address']?.toString() ?? '');
    final phoneCtrl = TextEditingController(text: r['phone']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: r['email']?.toString() ?? '');
    final openingCtrl = TextEditingController(text: r['openingTime']?.toString() ?? '09:00');
    final closingCtrl = TextEditingController(text: r['closingTime']?.toString() ?? '23:00');
    final prefixCtrl = TextEditingController(text: r['orderPrefix']?.toString() ?? 'ORD');

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Restaurant'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Restaurant Name *')),
                    const SizedBox(height: 12),
                    TextField(controller: slugCtrl, decoration: const InputDecoration(labelText: 'Slug *')),
                    const SizedBox(height: 12),
                    TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Address *')),
                    const SizedBox(height: 12),
                    TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone *')),
                    const SizedBox(height: 12),
                    TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email (optional)')),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: openingCtrl, decoration: const InputDecoration(labelText: 'Opening (HH:MM)'))),
                        const SizedBox(width: 12),
                        Expanded(child: TextField(controller: closingCtrl, decoration: const InputDecoration(labelText: 'Closing (HH:MM)'))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: prefixCtrl, decoration: const InputDecoration(labelText: 'Order prefix')),
                    if (loadingError != null) ...[
                      const SizedBox(height: 12),
                      Text(loadingError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final name = nameCtrl.text.trim();
                        final slug = slugCtrl.text.trim().toLowerCase();
                        final address = addressCtrl.text.trim();
                        final phone = phoneCtrl.text.trim();
                        final email = emailCtrl.text.trim();
                        if (name.isEmpty || slug.isEmpty || address.isEmpty || phone.isEmpty) {
                          setDialogState(() => loadingError = 'Name, slug, address and phone are required.');
                          return;
                        }
                        setDialogState(() {
                          isSubmitting = true;
                          loadingError = null;
                        });
                        try {
                          await ref.read(superAdminApiProvider).updateRestaurant(id, {
                            'name': name,
                            'slug': slug,
                            'address': address,
                            'phone': phone,
                            'email': email.isEmpty ? '' : email,
                            'openingTime': openingCtrl.text.trim().isNotEmpty ? openingCtrl.text.trim() : '09:00',
                            'closingTime': closingCtrl.text.trim().isNotEmpty ? closingCtrl.text.trim() : '23:00',
                            'orderPrefix': prefixCtrl.text.trim().isNotEmpty ? prefixCtrl.text.trim().toUpperCase() : 'ORD',
                          });
                          if (dialogContext.mounted) Navigator.pop(dialogContext);
                          ref.invalidate(allRestaurantsProvider);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restaurant updated.')));
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            loadingError = e.toString().replaceFirst('DioException [bad response]: ', '');
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.platformAccent),
                child: isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleRestaurantStatus(BuildContext context, Map<String, dynamic> r) async {
    final id = r['id'] as String?;
    if (id == null) return;
    final isActive = r['isActive'] != false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isActive ? 'Deactivate restaurant?' : 'Activate restaurant?'),
        content: Text(isActive
            ? 'The restaurant will be hidden from listings. You can activate it again later.'
            : 'The restaurant will be visible again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(superAdminApiProvider).updateRestaurantStatus(id, !isActive);
      ref.invalidate(allRestaurantsProvider);
      ref.invalidate(superAdminStatsProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isActive ? 'Restaurant deactivated.' : 'Restaurant activated.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _confirmDeleteRestaurant(BuildContext context, Map<String, dynamic> r) async {
    final id = r['id'] as String?;
    final name = r['name']?.toString() ?? 'Restaurant';
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete restaurant?'),
        content: Text('This will deactivate "$name". You can reactivate it from the table.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(style: TextButton.styleFrom(foregroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(superAdminApiProvider).deleteRestaurant(id);
      ref.invalidate(allRestaurantsProvider);
      ref.invalidate(superAdminStatsProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Restaurant deactivated.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }
}
