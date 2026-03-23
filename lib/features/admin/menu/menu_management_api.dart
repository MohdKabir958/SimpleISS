import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../../../shared/models/menu_item_model.dart';

part 'menu_management_api.g.dart';

class MenuManagementApi {
  final Dio _dio;

  MenuManagementApi(this._dio);

  // Categories
  Future<List<MenuCategoryModel>> getCategories() async {
    final response = await _dio.get('/restaurant/categories');
    final List data = response.data['data'];
    return data.map((json) => MenuCategoryModel.fromJson(json)).toList();
  }

  Future<MenuCategoryModel> createCategory(String name, String? description) async {
    final response = await _dio.post('/restaurant/categories', data: {
      'name': name,
      'description': description,
    });
    return MenuCategoryModel.fromJson(response.data['data']);
  }

  Future<MenuCategoryModel> updateCategory(String id, String name, String? description) async {
    final response = await _dio.put('/restaurant/categories/$id', data: {
      'name': name,
      'description': description,
    });
    return MenuCategoryModel.fromJson(response.data['data']);
  }

  Future<void> deleteCategory(String id) async {
    await _dio.delete('/restaurant/categories/$id');
  }

  Map<String, dynamic> _multipartFields({
    required String name,
    required double price,
    required String categoryId,
    String? description,
    required bool isVeg,
    required bool isAvailable,
  }) {
    return {
      'name': name,
      'price': price.toString(),
      'categoryId': categoryId,
      'isVeg': isVeg.toString(),
      'isAvailable': isAvailable.toString(),
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
    };
  }

  /// Create item. Pass [imageBytes] + [imageFilename] for upload (restaurant admin); no URL field.
  Future<MenuItemModel> createMenuItem({
    required String name,
    required double price,
    required String categoryId,
    String? description,
    required bool isVeg,
    required bool isAvailable,
    Uint8List? imageBytes,
    String? imageFilename,
  }) async {
    if (imageBytes != null && imageFilename != null && imageFilename.isNotEmpty) {
      final formData = FormData.fromMap({
        ..._multipartFields(
          name: name,
          price: price,
          categoryId: categoryId,
          description: description,
          isVeg: isVeg,
          isAvailable: isAvailable,
        ),
        'image': MultipartFile.fromBytes(imageBytes, filename: imageFilename),
      });
      final response = await _dio.post('/restaurant/items', data: formData);
      return MenuItemModel.fromJson(response.data['data']);
    }

    final response = await _dio.post('/restaurant/items', data: {
      'name': name,
      'price': price,
      'categoryId': categoryId,
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'isVeg': isVeg,
      'isAvailable': isAvailable,
    });
    return MenuItemModel.fromJson(response.data['data']);
  }

  Future<MenuItemModel> updateMenuItem(
    String id, {
    required String name,
    required double price,
    required String categoryId,
    String? description,
    required bool isVeg,
    required bool isAvailable,
    Uint8List? imageBytes,
    String? imageFilename,
  }) async {
    if (imageBytes != null && imageFilename != null && imageFilename.isNotEmpty) {
      final formData = FormData.fromMap({
        ..._multipartFields(
          name: name,
          price: price,
          categoryId: categoryId,
          description: description,
          isVeg: isVeg,
          isAvailable: isAvailable,
        ),
        'image': MultipartFile.fromBytes(imageBytes, filename: imageFilename),
      });
      final response = await _dio.put('/restaurant/items/$id', data: formData);
      return MenuItemModel.fromJson(response.data['data']);
    }

    final response = await _dio.put('/restaurant/items/$id', data: {
      'name': name,
      'price': price,
      'categoryId': categoryId,
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      'isVeg': isVeg,
      'isAvailable': isAvailable,
    });
    return MenuItemModel.fromJson(response.data['data']);
  }

  Future<void> deleteMenuItem(String id) async {
    await _dio.delete('/restaurant/items/$id');
  }

  Future<void> toggleItemAvailability(String id, bool available) async {
    await _dio.patch('/restaurant/items/$id/availability', data: {
      'isAvailable': available,
    });
  }
}

@Riverpod(keepAlive: true)
MenuManagementApi menuManagementApi(Ref ref) {
  return MenuManagementApi(ref.watch(apiClientProvider));
}
