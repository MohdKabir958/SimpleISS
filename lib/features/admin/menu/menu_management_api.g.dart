// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_management_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(menuManagementApi)
final menuManagementApiProvider = MenuManagementApiProvider._();

final class MenuManagementApiProvider
    extends
        $FunctionalProvider<
          MenuManagementApi,
          MenuManagementApi,
          MenuManagementApi
        >
    with $Provider<MenuManagementApi> {
  MenuManagementApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuManagementApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuManagementApiHash();

  @$internal
  @override
  $ProviderElement<MenuManagementApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MenuManagementApi create(Ref ref) {
    return menuManagementApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MenuManagementApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MenuManagementApi>(value),
    );
  }
}

String _$menuManagementApiHash() => r'73af51addd1bcaf8155a1912ab4cbf8218b2e419';
