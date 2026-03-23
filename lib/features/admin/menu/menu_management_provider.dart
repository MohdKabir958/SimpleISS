import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'menu_management_api.dart';
import '../dashboard/dashboard_provider.dart';
import '../../../shared/models/menu_item_model.dart';

part 'menu_management_provider.g.dart';

@riverpod
class MenuCategories extends _$MenuCategories {
  @override
  FutureOr<List<MenuCategoryModel>> build() async {
    return ref.watch(menuManagementApiProvider).getCategories();
  }

  Future<void> addCategory(String name, String? description) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(menuManagementApiProvider).createCategory(name, description);
      return ref.read(menuManagementApiProvider).getCategories();
    });
  }

  Future<void> removeCategory(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(menuManagementApiProvider).deleteCategory(id);
      return ref.read(menuManagementApiProvider).getCategories();
    });
  }
}

@riverpod
class MenuItemAction extends _$MenuItemAction {
  @override
  FutureOr<void> build() {}

  Future<void> toggleAvailability(String id, bool available) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(menuManagementApiProvider).toggleItemAvailability(id, available);
      ref.invalidate(menuCategoriesProvider);
      ref.invalidate(dashboardStatsProvider);
    });
  }

  Future<void> deleteItem(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(menuManagementApiProvider).deleteMenuItem(id);
      ref.invalidate(menuCategoriesProvider);
      ref.invalidate(dashboardStatsProvider);
    });
  }
}
