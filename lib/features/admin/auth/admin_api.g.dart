// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminApi)
final adminApiProvider = AdminApiProvider._();

final class AdminApiProvider
    extends $FunctionalProvider<AdminApi, AdminApi, AdminApi>
    with $Provider<AdminApi> {
  AdminApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminApiHash();

  @$internal
  @override
  $ProviderElement<AdminApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AdminApi create(Ref ref) {
    return adminApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminApi>(value),
    );
  }
}

String _$adminApiHash() => r'afeb718a0ae02a93b75ce7bb147c45a5f343a13e';
