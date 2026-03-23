// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CartNotifier)
final cartProvider = CartNotifierProvider._();

final class CartNotifierProvider
    extends $NotifierProvider<CartNotifier, List<OrderItemModel>> {
  CartNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cartProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cartNotifierHash();

  @$internal
  @override
  CartNotifier create() => CartNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<OrderItemModel> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<OrderItemModel>>(value),
    );
  }
}

String _$cartNotifierHash() => r'05513b0e7d935f02412f0a0e4cb0f87738c6fcc8';

abstract class _$CartNotifier extends $Notifier<List<OrderItemModel>> {
  List<OrderItemModel> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<OrderItemModel>, List<OrderItemModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<OrderItemModel>, List<OrderItemModel>>,
              List<OrderItemModel>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
