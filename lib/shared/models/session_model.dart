import 'package:freezed_annotation/freezed_annotation.dart';
import 'order_model.dart';
import 'restaurant_model.dart';
import 'table_model.dart';

part 'session_model.freezed.dart';
part 'session_model.g.dart';

@freezed
abstract class SessionModel with _$SessionModel {
  const SessionModel._();

  const factory SessionModel({
    required String id,
    required String tableId,
    required String restaurantId,
    required String status,
    required double totalAmount,
    required String startedAt,
    @Default([]) List<OrderModel> orders,
    Restaurant? restaurant,
    TableModel? table,
  }) = _SessionModel;

  factory SessionModel.fromJson(Map<String, dynamic> json) => _$SessionModelFromJson(json);
}
