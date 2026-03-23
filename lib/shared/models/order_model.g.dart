// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    _OrderItemModel(
      id: json['id'] as String,
      menuItemId: json['menuItemId'] as String,
      itemName: json['itemName'] as String,
      itemPrice: (json['itemPrice'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$OrderItemModelToJson(_OrderItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'menuItemId': instance.menuItemId,
      'itemName': instance.itemName,
      'itemPrice': instance.itemPrice,
      'quantity': instance.quantity,
      'notes': instance.notes,
    };

_OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => _OrderModel(
  id: json['id'] as String,
  orderNumber: json['orderNumber'] as String,
  sessionId: json['sessionId'] as String,
  status: json['status'] as String,
  totalAmount: (json['totalAmount'] as num).toDouble(),
  notes: json['notes'] as String?,
  rejectionReason: json['rejectionReason'] as String?,
  placedAt: json['placedAt'] as String,
  acceptedAt: json['acceptedAt'] as String?,
  preparedAt: json['preparedAt'] as String?,
  readyAt: json['readyAt'] as String?,
  servedAt: json['servedAt'] as String?,
  completedAt: json['completedAt'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$OrderModelToJson(_OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNumber': instance.orderNumber,
      'sessionId': instance.sessionId,
      'status': instance.status,
      'totalAmount': instance.totalAmount,
      'notes': instance.notes,
      'rejectionReason': instance.rejectionReason,
      'placedAt': instance.placedAt,
      'acceptedAt': instance.acceptedAt,
      'preparedAt': instance.preparedAt,
      'readyAt': instance.readyAt,
      'servedAt': instance.servedAt,
      'completedAt': instance.completedAt,
      'items': instance.items,
    };
