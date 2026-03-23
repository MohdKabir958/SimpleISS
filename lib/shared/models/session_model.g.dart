// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionModel _$SessionModelFromJson(Map<String, dynamic> json) =>
    _SessionModel(
      id: json['id'] as String,
      tableId: json['tableId'] as String,
      restaurantId: json['restaurantId'] as String,
      status: json['status'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      startedAt: json['startedAt'] as String,
      orders:
          (json['orders'] as List<dynamic>?)
              ?.map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      restaurant: json['restaurant'] == null
          ? null
          : Restaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
      table: json['table'] == null
          ? null
          : TableModel.fromJson(json['table'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SessionModelToJson(_SessionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tableId': instance.tableId,
      'restaurantId': instance.restaurantId,
      'status': instance.status,
      'totalAmount': instance.totalAmount,
      'startedAt': instance.startedAt,
      'orders': instance.orders,
      'restaurant': instance.restaurant,
      'table': instance.table,
    };
