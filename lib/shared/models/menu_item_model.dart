import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_item_model.freezed.dart';
part 'menu_item_model.g.dart';

@freezed
abstract class MenuItemModel with _$MenuItemModel {
  const MenuItemModel._();

  const factory MenuItemModel({
    required String id,
    required String categoryId,
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    @Default(false) bool isVeg,
    @Default(true) bool isAvailable,
  }) = _MenuItemModel;

  factory MenuItemModel.fromJson(Map<String, dynamic> json) => _$MenuItemModelFromJson(json);
}

@freezed
abstract class MenuCategoryModel with _$MenuCategoryModel {
  const MenuCategoryModel._();

  const factory MenuCategoryModel({
    required String id,
    required String name,
    String? description,
    String? imageUrl,
    @Default([]) List<MenuItemModel> items,
  }) = _MenuCategoryModel;

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) => _$MenuCategoryModelFromJson(json);
}
