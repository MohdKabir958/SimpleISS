import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../reports/reports_api.dart';
import '../orders/order_management_api.dart';

part 'dashboard_provider.g.dart';

@riverpod
Future<Map<String, dynamic>> dashboardStats(Ref ref) async {
  return ref.watch(reportsApiProvider).getStats();
}

@riverpod
Future<List<dynamic>> recentOrders(Ref ref) async {
  final orders = await ref.watch(orderManagementApiProvider).getOrders();
  // Return the first 5 recent orders or just all
  final list = orders as List<dynamic>;
  // For a dashboard, maybe just return a slice if it's too large, but for now just the list
  return list.take(10).toList();
}
