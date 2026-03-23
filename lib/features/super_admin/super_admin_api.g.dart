// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'super_admin_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(superAdminApi)
final superAdminApiProvider = SuperAdminApiProvider._();

final class SuperAdminApiProvider
    extends $FunctionalProvider<SuperAdminApi, SuperAdminApi, SuperAdminApi>
    with $Provider<SuperAdminApi> {
  SuperAdminApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'superAdminApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$superAdminApiHash();

  @$internal
  @override
  $ProviderElement<SuperAdminApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SuperAdminApi create(Ref ref) {
    return superAdminApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SuperAdminApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SuperAdminApi>(value),
    );
  }
}

String _$superAdminApiHash() => r'97a9ef3a4d463810b5c0e0709d9737bcae61a58c';
