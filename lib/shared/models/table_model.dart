import 'package:freezed_annotation/freezed_annotation.dart';

part 'table_model.freezed.dart';
part 'table_model.g.dart';

@freezed
abstract class TableModel with _$TableModel {
  const TableModel._();

  const factory TableModel({
    required String id,
    required String restaurantId,
    required int tableNumber,
    required int capacity,
    String? qrCodeUrl,
    @Default(true) bool isActive,
  }) = _TableModel;

  factory TableModel.fromJson(Map<String, dynamic> json) => _$TableModelFromJson(json);
}
