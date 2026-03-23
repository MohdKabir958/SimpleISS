// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(KitchenOrders)
final kitchenOrdersProvider = KitchenOrdersProvider._();

final class KitchenOrdersProvider
    extends $AsyncNotifierProvider<KitchenOrders, List<OrderModel>> {
  KitchenOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenOrdersHash();

  @$internal
  @override
  KitchenOrders create() => KitchenOrders();
}

String _$kitchenOrdersHash() => r'588e45975c810d5015b0423d12fbe5ede3c1e71e';

abstract class _$KitchenOrders extends $AsyncNotifier<List<OrderModel>> {
  FutureOr<List<OrderModel>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<OrderModel>>, List<OrderModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<OrderModel>>, List<OrderModel>>,
              AsyncValue<List<OrderModel>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(kitchenOrderHistory)
final kitchenOrderHistoryProvider = KitchenOrderHistoryProvider._();

final class KitchenOrderHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OrderModel>>,
          List<OrderModel>,
          FutureOr<List<OrderModel>>
        >
    with $FutureModifier<List<OrderModel>>, $FutureProvider<List<OrderModel>> {
  KitchenOrderHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenOrderHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenOrderHistoryHash();

  @$internal
  @override
  $FutureProviderElement<List<OrderModel>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<OrderModel>> create(Ref ref) {
    return kitchenOrderHistory(ref);
  }
}

String _$kitchenOrderHistoryHash() =>
    r'adcd24f9f8dcb2363659ec792ae46a3d32b47fec';
