// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_management_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(orderManagementApi)
final orderManagementApiProvider = OrderManagementApiProvider._();

final class OrderManagementApiProvider
    extends
        $FunctionalProvider<
          OrderManagementApi,
          OrderManagementApi,
          OrderManagementApi
        >
    with $Provider<OrderManagementApi> {
  OrderManagementApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'orderManagementApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$orderManagementApiHash();

  @$internal
  @override
  $ProviderElement<OrderManagementApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OrderManagementApi create(Ref ref) {
    return orderManagementApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OrderManagementApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OrderManagementApi>(value),
    );
  }
}

String _$orderManagementApiHash() =>
    r'b038cf88bd658d67950a896bb629772d48770ff3';
