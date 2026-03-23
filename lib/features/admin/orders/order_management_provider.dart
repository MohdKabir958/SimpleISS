import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'order_management_api.dart';
import '../../../shared/models/order_model.dart';

part 'order_management_provider.g.dart';

@riverpod
class AdminOrders extends _$AdminOrders {
  @override
  FutureOr<List<OrderModel>> build() async {
    return ref.watch(orderManagementApiProvider).getOrders();
  }

  Future<void> updateStatus(String id, String status) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(orderManagementApiProvider).updateOrderStatus(id, status);
      return ref.refresh(orderManagementApiProvider).getOrders();
    });
  }
}
