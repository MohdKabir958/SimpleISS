// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_management_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(billingManagementApi)
final billingManagementApiProvider = BillingManagementApiProvider._();

final class BillingManagementApiProvider
    extends
        $FunctionalProvider<
          BillingManagementApi,
          BillingManagementApi,
          BillingManagementApi
        >
    with $Provider<BillingManagementApi> {
  BillingManagementApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'billingManagementApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$billingManagementApiHash();

  @$internal
  @override
  $ProviderElement<BillingManagementApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BillingManagementApi create(Ref ref) {
    return billingManagementApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BillingManagementApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BillingManagementApi>(value),
    );
  }
}

String _$billingManagementApiHash() =>
    r'6022c331ea03441c202f9583a4eee518d78567f8';
