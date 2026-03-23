import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/menu_item_model.dart';
import '../../../shared/models/order_model.dart';

part 'cart_provider.g.dart';

@Riverpod(keepAlive: true)
class CartNotifier extends _$CartNotifier {
  @override
  List<OrderItemModel> build() => [];

  void addItem(MenuItemModel item, {int quantity = 1, String? notes}) {
    final existingIndex = state.indexWhere((element) => element.menuItemId == item.id);
    
    if (existingIndex >= 0) {
      // Update quantity
      final newQuantity = state[existingIndex].quantity + quantity;
      state = [
        ...state.sublist(0, existingIndex),
        state[existingIndex].copyWith(quantity: newQuantity, notes: notes ?? state[existingIndex].notes),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // Add new
      state = [
        ...state,
        OrderItemModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // Temporary ID
          menuItemId: item.id,
          itemName: item.name,
          itemPrice: item.price,
          quantity: quantity,
          notes: notes,
        )
      ];
    }
  }

  void removeItem(String orderItemId) {
    state = state.where((item) => item.id != orderItemId).toList();
  }

  void updateQuantity(String orderItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(orderItemId);
      return;
    }
    
    state = [
      for (final item in state)
        if (item.id == orderItemId) item.copyWith(quantity: newQuantity) else item,
    ];
  }

  void clearCart() {
    state = [];
  }

  void setCartFromOrderItems(List<OrderItemModel> items) {
    state = items
        .map(
          (i) => i.copyWith(
            id: '${DateTime.now().millisecondsSinceEpoch}-${i.menuItemId}',
          ),
        )
        .toList();
  }

  int quantityForMenuItem(String menuItemId) {
    for (final item in state) {
      if (item.menuItemId == menuItemId) return item.quantity;
    }
    return 0;
  }

  void incrementItem(MenuItemModel item) {
    addItem(item, quantity: 1);
  }

  void decrementItemByMenuItemId(String menuItemId) {
    for (final item in state) {
      if (item.menuItemId == menuItemId) {
        updateQuantity(item.id, item.quantity - 1);
        return;
      }
    }
  }

  double get totalAmount {
    return state.fold(0.0, (sum, item) => sum + (item.itemPrice * item.quantity));
  }
}
