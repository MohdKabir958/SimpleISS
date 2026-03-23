// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(customerAuthApi)
final customerAuthApiProvider = CustomerAuthApiProvider._();

final class CustomerAuthApiProvider
    extends
        $FunctionalProvider<CustomerAuthApi, CustomerAuthApi, CustomerAuthApi>
    with $Provider<CustomerAuthApi> {
  CustomerAuthApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerAuthApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerAuthApiHash();

  @$internal
  @override
  $ProviderElement<CustomerAuthApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CustomerAuthApi create(Ref ref) {
    return customerAuthApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CustomerAuthApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CustomerAuthApi>(value),
    );
  }
}

String _$customerAuthApiHash() => r'3abddca3ab54f51046d4ebd30700cf2cf8e38c73';

@ProviderFor(CustomerAuthState)
final customerAuthStateProvider = CustomerAuthStateProvider._();

final class CustomerAuthStateProvider
    extends $AsyncNotifierProvider<CustomerAuthState, Map<String, dynamic>?> {
  CustomerAuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerAuthStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerAuthStateHash();

  @$internal
  @override
  CustomerAuthState create() => CustomerAuthState();
}

String _$customerAuthStateHash() => r'dc20d70034a1caf7dc8aec850a0a10243bda3741';

abstract class _$CustomerAuthState
    extends $AsyncNotifier<Map<String, dynamic>?> {
  FutureOr<Map<String, dynamic>?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<Map<String, dynamic>?>, Map<String, dynamic>?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Map<String, dynamic>?>,
                Map<String, dynamic>?
              >,
              AsyncValue<Map<String, dynamic>?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
