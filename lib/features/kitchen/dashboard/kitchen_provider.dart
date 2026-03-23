import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../admin/orders/order_management_api.dart';
import '../../../shared/models/order_model.dart';

part 'kitchen_provider.g.dart';

@riverpod
class KitchenOrders extends _$KitchenOrders {
  @override
  FutureOr<List<OrderModel>> build() async {
    return await ref.watch(orderManagementApiProvider).getActiveOrders();
  }

  Future<void> updateItemStatus(String orderId, String status, {String? reason}) async {
    await ref.read(orderManagementApiProvider).updateOrderStatus(orderId, status, reason: reason);
    state = AsyncData(await ref.read(orderManagementApiProvider).getActiveOrders());
  }
}

@riverpod
Future<List<OrderModel>> kitchenOrderHistory(Ref ref) async {
  final allOrders = await ref.watch(orderManagementApiProvider).getOrders();
  return allOrders.where((o) => ['SERVED', 'COMPLETED', 'REJECTED', 'CANCELLED'].contains(o.status.toUpperCase())).toList();
}
