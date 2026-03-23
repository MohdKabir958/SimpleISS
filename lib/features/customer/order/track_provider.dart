import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/order_model.dart';
import '../../../shared/services/storage_service.dart';
import '../welcome/customer_api.dart';

part 'track_provider.g.dart';

@riverpod
class OrderTrack extends _$OrderTrack {
  @override
  FutureOr<List<OrderModel>> build() async {
    final storage = ref.watch(storageServiceProvider);
    final sessionId = storage.getSessionId();
    
    if (sessionId == null) return [];
    return ref.watch(customerApiProvider).getSessionOrders(sessionId);
  }

  void updateOrderStatus(String orderId, String newStatus) {
    if (state.value == null) return;
    
    final currentOrders = state.value!;
    final index = currentOrders.indexWhere((o) => o.id == orderId);
    
    if (index >= 0) {
      final updatedOrder = currentOrders[index].copyWith(status: newStatus);
      final newOrders = [...currentOrders];
      newOrders[index] = updatedOrder;
      state = AsyncData(newOrders);
    } else {
      // It's a new order we don't have yet. Refresh all.
      ref.invalidateSelf();
    }
  }
}
