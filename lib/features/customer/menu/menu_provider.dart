import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../welcome/customer_api.dart';
import '../../../shared/models/menu_item_model.dart';
import '../../../shared/models/restaurant_model.dart';

part 'menu_provider.g.dart';

@riverpod
class MenuState extends _$MenuState {
  @override
  FutureOr<Map<String, dynamic>> build({required String slug, required String tableId}) async {
    final api = ref.watch(customerApiProvider);
    final response = await api.getPublicMenu(slug, tableId);
    
    // Parse categories; inject categoryId on each item (public API may omit it; cached payloads may be stale).
    final List<dynamic> categoriesRaw = response['data']['categories'];
    final categories = categoriesRaw.map((e) {
      final cat = Map<String, dynamic>.from(e as Map<String, dynamic>);
      final catId = cat['id'] as String;
      final itemsRaw = cat['items'] as List<dynamic>? ?? [];
      cat['items'] = itemsRaw.map((item) {
        final m = Map<String, dynamic>.from(item as Map<String, dynamic>);
        m['categoryId'] = m['categoryId'] ?? catId;
        return m;
      }).toList();
      return MenuCategoryModel.fromJson(cat);
    }).toList();
    
    final restaurantRaw = response['data']['restaurant'];
    final restaurant = Restaurant.fromJson(restaurantRaw);

    return {
      'categories': categories,
      'restaurant': restaurant,
      'table': response['data']['table'],
    };
  }
}
