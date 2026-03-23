import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'menu_provider.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/menu_item_model.dart';
import '../../../shared/widgets/error_widget.dart';
import '../cart/cart_provider.dart';

class CustomerMenuScreen extends ConsumerWidget {
  final String slug;
  final String tableId;

  const CustomerMenuScreen({
    super.key,
    required this.slug,
    required this.tableId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuStateAsync = ref.watch(menuStateProvider(slug: slug, tableId: tableId));

    return Scaffold(
      appBar: AppBar(
        title: menuStateAsync.when(
          data: (data) => Text(data['restaurant'].name),
          loading: () => const Text('Loading...'),
          error: (_, _) => const Text('Error'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/r/$slug/t/$tableId/history'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.push('/r/$slug/t/$tableId/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/r/$slug/t/$tableId/track'),
          ),
        ],
      ),
      body: menuStateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, stack) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(menuStateProvider(slug: slug, tableId: tableId)),
        ),
        data: (data) {
          final List<MenuCategoryModel> categories = data['categories'];
          
          if (categories.isEmpty) {
            return const Center(child: Text('No menu items available currently.'));
          }

          final visibleCategories =
              categories.where((category) => category.items.isNotEmpty).toList();
          if (visibleCategories.isEmpty) {
            return const Center(child: Text('No menu items available currently.'));
          }

          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 90),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Our Menu',
                  style: AppTextStyles.h1,
                ),
              ),
              for (final category in visibleCategories) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    category.name,
                    style: AppTextStyles.h2,
                  ),
                ),
                for (final item in category.items) _MenuItemTile(item: item),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/r/$slug/t/$tableId/cart'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.shopping_cart, color: Colors.white),
        label: const Text('View Cart', style: TextStyle(color: Colors.white)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _MenuItemTile extends ConsumerWidget {
  final MenuItemModel item;

  const _MenuItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final quantity = cartItems
        .where((e) => e.menuItemId == item.id)
        .fold<int>(0, (sum, e) => sum + e.quantity);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                child: Image.network(
                  item.imageUrl!,
                  width: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
                ),
              )
            else
              _buildPlaceholderImage(),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: AppTextStyles.h4,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isVeg)
                          const Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.eco, color: Colors.green, size: 20),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (item.description != null && item.description!.isNotEmpty)
                      Text(
                        item.description!,
                        style: AppTextStyles.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const Spacer(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${item.price.toStringAsFixed(2)}',
                          style: AppTextStyles.price,
                        ),
                        if (item.isAvailable)
                          quantity == 0
                              ? SizedBox(
                                  height: 32,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      ref.read(cartProvider.notifier).incrementItem(item);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Text('Add'),
                                  ),
                                )
                              : Container(
                                  height: 34,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: AppColors.primary.withAlpha(90)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                        padding: EdgeInsets.zero,
                                        iconSize: 18,
                                        onPressed: () {
                                          ref.read(cartProvider.notifier).decrementItemByMenuItemId(item.id);
                                        },
                                        icon: const Icon(Icons.remove, color: AppColors.primary),
                                      ),
                                      Text(
                                        '$quantity',
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                        padding: EdgeInsets.zero,
                                        iconSize: 18,
                                        onPressed: () {
                                          ref.read(cartProvider.notifier).incrementItem(item);
                                        },
                                        icon: const Icon(Icons.add, color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                )
                        else
                          Text(
                            'Sold Out',
                            style: AppTextStyles.caption.copyWith(color: AppColors.error),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 100,
      decoration: const BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomLeft: Radius.circular(12),
        ),
      ),
      child: const Center(
        child: Icon(Icons.restaurant, color: AppColors.textDisabled, size: 32),
      ),
    );
  }
}
