import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'restaurant_model.freezed.dart';
part 'restaurant_model.g.dart';

@freezed
abstract class Restaurant with _$Restaurant {
  const Restaurant._();

  const factory Restaurant({
    required String id,
    required String name,
    required String slug,
    String? logo,
    /// Public menu API may omit these; default keeps JSON parsing safe.
    @JsonKey(defaultValue: '') required String address,
    @JsonKey(defaultValue: '') required String phone,
    String? email,
    @Default(true) bool isActive,
    required String openingTime,
    required String closingTime,
  }) = _Restaurant;

  factory Restaurant.fromJson(Map<String, dynamic> json) => _$RestaurantFromJson(json);
}
