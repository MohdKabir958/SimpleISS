// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TableModel _$TableModelFromJson(Map<String, dynamic> json) => _TableModel(
  id: json['id'] as String,
  restaurantId: json['restaurantId'] as String,
  tableNumber: (json['tableNumber'] as num).toInt(),
  capacity: (json['capacity'] as num).toInt(),
  qrCodeUrl: json['qrCodeUrl'] as String?,
  isActive: json['isActive'] as bool? ?? true,
);

Map<String, dynamic> _$TableModelToJson(_TableModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'restaurantId': instance.restaurantId,
      'tableNumber': instance.tableNumber,
      'capacity': instance.capacity,
      'qrCodeUrl': instance.qrCodeUrl,
      'isActive': instance.isActive,
    };
