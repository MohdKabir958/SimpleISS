// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_management_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tableManagementApi)
final tableManagementApiProvider = TableManagementApiProvider._();

final class TableManagementApiProvider
    extends
        $FunctionalProvider<
          TableManagementApi,
          TableManagementApi,
          TableManagementApi
        >
    with $Provider<TableManagementApi> {
  TableManagementApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableManagementApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableManagementApiHash();

  @$internal
  @override
  $ProviderElement<TableManagementApi> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TableManagementApi create(Ref ref) {
    return tableManagementApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TableManagementApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TableManagementApi>(value),
    );
  }
}

String _$tableManagementApiHash() =>
    r'a48ad1615df3dd654593a84ed3c1baaa166f330a';
