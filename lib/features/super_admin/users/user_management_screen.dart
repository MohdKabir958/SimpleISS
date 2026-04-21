import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/super_admin_provider.dart';
import '../super_admin_api.dart';
import '../shared/super_admin_layout.dart';
import '../shared/scrollable_admin_table.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  String _searchQuery = '';
  String _roleFilter = 'All Users';

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);
    // Keep restaurant list warm so Add User dropdown stays aligned with Restaurants tab.
    ref.watch(allRestaurantsProvider);

    return SuperAdminLayout(
      currentPath: '/super-admin/users',
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('User Management', style: AppTextStyles.h2),
                      const SizedBox(height: 4),
                      Text(
                        'Restaurant admins and platform accounts. Kitchen staff are added under each restaurant’s Settings → Staff.',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () => _showAddUserDialog(context),
                  icon: const Icon(Icons.person_add_alt_1, size: 20),
                  label: const Text('Add User'),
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
                child: usersAsync.when(
                  data: (users) {
                    final filtered = users.where((u) {
                      final nameMatch = (u['name'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                       (u['email'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase());
                      final roleMatch = _roleFilter == 'All Users' ||
                                       (_roleFilter == 'Restaurant Admins' && u['role'] == 'RESTAURANT_ADMIN');
                      return nameMatch && roleMatch;
                    }).toList();
                    return _buildUserTable(context, filtered);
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
                      hintText: 'Search by name or email...',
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
        _buildFilterTab('All Users', _roleFilter == 'All Users'),
        const SizedBox(width: 8),
        _buildFilterTab('Restaurant Admins', _roleFilter == 'Restaurant Admins'),
      ],
    );
  }

  Widget _buildFilterTab(String label, bool isActive) {
    return InkWell(
      onTap: () => setState(() => _roleFilter = label),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.platformAccent.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? AppColors.platformAccent : AppColors.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.bold,
            color: isActive ? AppColors.platformAccent : AppColors.platformTextSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildUserTable(BuildContext context, List<dynamic> users) {
    if (users.isEmpty) return const Center(child: Text('No users found.'));

    return ScrollableAdminTable(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.divider),
        child: DataTable(
          columnSpacing: 60,
          headingRowColor: WidgetStateProperty.all(AppColors.platformBackground.withOpacity(0.5)),
          columns: [
            DataColumn(label: Text('User Info', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Role', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Restaurant', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Created At', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Status', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Actions', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold))),
          ],
          rows: users.map((u) {
            return DataRow(cells: [
              DataCell(Row(
                children: [
                  CircleAvatar(radius: 16, backgroundColor: Colors.accents[u['id'].hashCode % Colors.accents.length].withOpacity(0.1),
                    child: Text(
                      (u['name'] != null && u['name'].toString().isNotEmpty) ? u['name'].toString()[0].toUpperCase() : 'U', 
                      style: TextStyle(color: Colors.accents[u['id'].hashCode % Colors.accents.length], fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(u['name'] ?? 'Unknown', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                      Text(u['email'] ?? '-', style: AppTextStyles.bodySmall),
                    ],
                  ),
                ],
              )),
              DataCell(_buildRoleBadge(u['role'] ?? 'USER')),
              DataCell(Text(u['restaurant']?['name'] ?? 'System', style: AppTextStyles.bodyMedium)),
              DataCell(Text(u['createdAt']?.toString().split('T')[0] ?? '-', style: AppTextStyles.bodySmall)),
              DataCell(_buildStatusBadge(u['isActive'] == true)),
              DataCell(Row(
                children: [
                  IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () {}),
                  IconButton(icon: const Icon(Icons.block, size: 20, color: Colors.orange), onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User status modification restricted.')));
                  }),
                ],
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    Color color = Colors.blue;
    if (role == 'SUPER_ADMIN') color = Colors.red;
    if (role == 'RESTAURANT_ADMIN') color = Colors.purple;
    if (role == 'KITCHEN_STAFF') color = Colors.teal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(role.replaceAll('_', ' '), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(isActive ? 'ACTIVE' : 'INACTIVE', style: TextStyle(color: isActive ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    // Always refetch so new restaurants from the Restaurants tab appear here immediately.
    ref.invalidate(allRestaurantsProvider);

    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String? selectedRestaurantId;
    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add Platform User'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email Address *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password *',
                        hintText: 'Min 8 chars, 1 upper, 1 lower, 1 number',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Consumer(
                      builder: (context, ref, _) {
                        final asyncRestaurants = ref.watch(allRestaurantsProvider);
                        return asyncRestaurants.when(
                          data: (restaurants) {
                            if (restaurants.isEmpty) {
                              return const Text(
                                'No restaurants yet. Add one under Platform → Restaurants, then open this dialog again.',
                                style: TextStyle(color: Colors.orange, fontSize: 12),
                              );
                            }
                            final ids = restaurants.map((r) => r['id'] as String?).whereType<String>().toSet();
                            final safeValue =
                                selectedRestaurantId != null && ids.contains(selectedRestaurantId)
                                    ? selectedRestaurantId
                                    : null;
                            return DropdownButtonFormField<String>(
                              decoration: const InputDecoration(labelText: 'Restaurant *'),
                              value: safeValue,
                              items: restaurants
                                  .map((r) => DropdownMenuItem(
                                        value: r['id'] as String?,
                                        child: Text(r['name']?.toString() ?? r['id']?.toString() ?? ''),
                                      ))
                                  .toList(),
                              onChanged: (v) => setDialogState(() => selectedRestaurantId = v),
                            );
                          },
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.platformAccent),
                              ),
                            ),
                          ),
                          error: (e, _) => Text(
                            'Could not load restaurants: $e',
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Role: Restaurant Admin (kitchen staff are added under that restaurant’s Settings → Staff).',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 12)),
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
                        final email = emailCtrl.text.trim().toLowerCase();
                        final password = passwordCtrl.text;
                        if (name.isEmpty || email.isEmpty || password.isEmpty) {
                          setDialogState(() => errorMessage = 'Name, email and password are required.');
                          return;
                        }
                        if (selectedRestaurantId == null || selectedRestaurantId!.isEmpty) {
                          setDialogState(() => errorMessage = 'Please select a restaurant.');
                          return;
                        }
                        if (password.length < 8) {
                          setDialogState(() => errorMessage = 'Password must be at least 8 characters.');
                          return;
                        }
                        setDialogState(() {
                          isSubmitting = true;
                          errorMessage = null;
                        });
                        try {
                          await ref.read(superAdminApiProvider).createUser({
                            'name': name,
                            'email': email,
                            'password': password,
                            'role': 'RESTAURANT_ADMIN',
                            'restaurantId': selectedRestaurantId,
                          });
                          if (dialogContext.mounted) Navigator.pop(dialogContext);
                          ref.invalidate(allUsersProvider);
                          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User created.')));
                        } catch (e) {
                          String msg = 'An unknown error occurred.';
                          if (e is DioException && e.response?.data != null) {
                            final data = e.response!.data;
                            if (data is Map && data['error'] != null) {
                              msg = data['error']['message'] ?? 'Validation failed.';
                              if (data['error']['details'] != null && data['error']['details']['fields'] != null) {
                                final fields = data['error']['details']['fields'] as Map;
                                if (fields.isNotEmpty) {
                                  msg += ': ' + fields.values.first.join(', ');
                                }
                              }
                            } else {
                              msg = e.message ?? e.toString();
                            }
                          } else {
                            msg = e.toString().replaceFirst('DioException [bad response]: ', '');
                          }
                          setDialogState(() {
                            isSubmitting = false;
                            errorMessage = msg.length > 150 ? '${msg.substring(0, 150)}...' : msg;
                          });
                        }
                      },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.platformAccent, foregroundColor: Colors.white),
                child: isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Add User'),
              ),
            ],
          );
        },
      ),
    );
  }
}
