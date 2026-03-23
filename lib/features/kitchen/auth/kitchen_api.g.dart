// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(kitchenApi)
final kitchenApiProvider = KitchenApiProvider._();

final class KitchenApiProvider
    extends $FunctionalProvider<KitchenApi, KitchenApi, KitchenApi>
    with $Provider<KitchenApi> {
  KitchenApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenApiHash();

  @$internal
  @override
  $ProviderElement<KitchenApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KitchenApi create(Ref ref) {
    return kitchenApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KitchenApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KitchenApi>(value),
    );
  }
}

String _$kitchenApiHash() => r'c11a086fbb512eb9679cd53c731282b4074ffe73';
