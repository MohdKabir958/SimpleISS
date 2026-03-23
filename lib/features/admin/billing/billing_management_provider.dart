import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'billing_management_api.dart';
import '../../../shared/models/session_model.dart';

part 'billing_management_provider.g.dart';

@riverpod
class ActiveSessions extends _$ActiveSessions {
  @override
  FutureOr<List<SessionModel>> build() async {
    final list = await ref.watch(billingManagementApiProvider).getPendingPayments();
    return list.map((json) => SessionModel.fromJson(json)).toList();
  }

  Future<void> confirmPayment(String paymentId, String method) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(billingManagementApiProvider).completePayment(paymentId, method);
      return await build();
    });
  }

  Future<void> closeSession(String sessionId, String paymentMethod) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(billingManagementApiProvider).closeSession(sessionId, paymentMethod);
      return await build();
    });
  }
}
