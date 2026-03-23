// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(customerApi)
final customerApiProvider = CustomerApiProvider._();

final class CustomerApiProvider
    extends $FunctionalProvider<CustomerApi, CustomerApi, CustomerApi>
    with $Provider<CustomerApi> {
  CustomerApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerApiHash();

  @$internal
  @override
  $ProviderElement<CustomerApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CustomerApi create(Ref ref) {
    return customerApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CustomerApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CustomerApi>(value),
    );
  }
}

String _$customerApiHash() => r'6a002ed61a9fc3470b2a777fb9142b8b09f78226';
