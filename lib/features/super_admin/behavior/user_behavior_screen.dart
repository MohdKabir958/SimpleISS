import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/super_admin_layout.dart';
import '../super_admin_api.dart';
import '../../../core/theme/text_styles.dart';

final behaviorRestaurantsProvider = FutureProvider<List<dynamic>>((ref) async {
  return ref.watch(superAdminApiProvider).getBehaviorRestaurants();
});

final restaurantBehaviorProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, restaurantId) async {
  return ref.watch(superAdminApiProvider).getRestaurantBehavior(restaurantId);
});

final behaviorCustomerOrdersProvider = FutureProvider.family<
    Map<String, dynamic>,
    ({String restaurantId, String customerId, String? tableId})>((ref, args) async {
  return ref.watch(superAdminApiProvider).getBehaviorCustomerOrders(
        restaurantId: args.restaurantId,
        customerId: args.customerId,
        tableId: args.tableId,
      );
});

class UserBehaviorScreen extends ConsumerStatefulWidget {
  const UserBehaviorScreen({super.key});

  @override
  ConsumerState<UserBehaviorScreen> createState() => _UserBehaviorScreenState();
}

class _UserBehaviorScreenState extends ConsumerState<UserBehaviorScreen> {
  String? _selectedRestaurantId;
  String? _selectedTableId;
  String? _selectedCustomerId;

  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(behaviorRestaurantsProvider);
    final behaviorAsync = _selectedRestaurantId == null
        ? const AsyncValue<Map<String, dynamic>>.data({})
        : ref.watch(restaurantBehaviorProvider(_selectedRestaurantId!));

    return SuperAdminLayout(
      currentPath: '/super-admin/behavior',
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: restaurantsAsync.when(
          data: (restaurants) => behaviorAsync.when(
            data: (data) => _buildCleanFlow(context, restaurants, data),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _buildCleanFlow(
    BuildContext context,
    List<dynamic> restaurants,
    Map<String, dynamic> data,
  ) {
    final restaurant = data['restaurant'] as Map<String, dynamic>? ?? {};
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    final tables = (data['tables'] as List<dynamic>? ?? []);
    final selectedTable = tables.cast<Map<String, dynamic>?>().firstWhere(
          (t) => t?['id']?.toString() == _selectedTableId,
          orElse: () => tables.isNotEmpty ? tables.first as Map<String, dynamic> : null,
        );
    final weeklyCustomers = (selectedTable?['weeklyCustomers'] as List<dynamic>? ?? []);

    return ListView(
      children: [
        Text('User Behaviour', style: AppTextStyles.h2),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedRestaurantId,
              decoration: const InputDecoration(labelText: 'Select Restaurant'),
              items: restaurants
                  .map((r) => DropdownMenuItem<String>(
                        value: r['id']?.toString(),
                        child: Text(r['name']?.toString() ?? ''),
                      ))
                  .toList(),
              onChanged: (v) => setState(() {
                _selectedRestaurantId = v;
                _selectedTableId = null;
                _selectedCustomerId = null;
              }),
            ),
          ),
        ),
        if (_selectedRestaurantId != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(restaurant['name']?.toString() ?? '', style: AppTextStyles.h3),
                  const SizedBox(height: 6),
                  Text('${restaurant['address'] ?? ''} | ${restaurant['phone'] ?? ''}'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _chip('Tables', '${summary['totalTables'] ?? 0}'),
                      _chip('Kitchen logins', '${summary['kitchenLogins'] ?? 0}'),
                      _chip('Customers visited', '${summary['totalCustomersVisited'] ?? 0}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Step 1: Choose table', style: AppTextStyles.h4),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in tables)
                        ChoiceChip(
                          label: Text('Table ${t['tableNumber']} (${t['customersVisited'] ?? 0})'),
                          selected: _selectedTableId == t['id']?.toString(),
                          onSelected: (_) => setState(() {
                            _selectedTableId = t['id']?.toString();
                            _selectedCustomerId = null;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_selectedTableId != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Step 2: Pick week and customer', style: AppTextStyles.h4),
                    const SizedBox(height: 8),
                    if (weeklyCustomers.isEmpty)
                      const Text('No customer data for this table yet.')
                    else
                      ...weeklyCustomers.map((week) {
                        final w = week as Map<String, dynamic>;
                        final customers = (w['customers'] as List<dynamic>? ?? []);
                        return ExpansionTile(
                          title: Text('Week: ${w['weekStart']}'),
                          subtitle: Text('${customers.length} customers'),
                          children: [
                            for (final c in customers)
                              ListTile(
                                title: Text(c['name']?.toString() ?? ''),
                                subtitle: Text(c['email']?.toString() ?? ''),
                                trailing: Text('Orders: ${c['ordersCount'] ?? 0}'),
                                onTap: () {
                                  setState(() => _selectedCustomerId = c['customerId']?.toString());
                                  _openCustomerDetailsPopup(context);
                                },
                              ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Future<void> _openCustomerDetailsPopup(BuildContext context) async {
    if (_selectedRestaurantId == null || _selectedCustomerId == null) return;
    final data = await ref.read(
      behaviorCustomerOrdersProvider((
        restaurantId: _selectedRestaurantId!,
        customerId: _selectedCustomerId!,
        tableId: _selectedTableId,
      )).future,
    );
    if (!context.mounted) return;

    final customer = data['customer'] as Map<String, dynamic>? ?? {};
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    final orders = (data['orders'] as List<dynamic>? ?? []);

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 640),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Customer Full Order Details', style: AppTextStyles.h3),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(customer['name']?.toString() ?? '-', style: AppTextStyles.h4),
                Text(customer['email']?.toString() ?? '-'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _chip('Total Orders', '${summary['totalOrders'] ?? 0}'),
                    _chip('Total Spent', '₹${summary['totalSpent'] ?? 0}'),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final o = orders[index] as Map<String, dynamic>;
                      final items = (o['items'] as List<dynamic>? ?? []);
                      final table = o['table'] as Map<String, dynamic>?;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(o['orderNumber']?.toString() ?? '-', style: AppTextStyles.h4),
                                  Text(o['status']?.toString() ?? ''),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Table: ${table?['tableNumber'] ?? '-'} | Total: ₹${o['totalAmount'] ?? 0}'),
                              const SizedBox(height: 6),
                              for (final i in items)
                                Text('${i['quantity']}x ${i['itemName']} (₹${i['itemPrice']})'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Text('$label: $value'),
    );
  }
}

