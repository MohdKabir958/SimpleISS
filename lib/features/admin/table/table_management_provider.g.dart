// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_management_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AdminTables)
final adminTablesProvider = AdminTablesProvider._();

final class AdminTablesProvider
    extends $AsyncNotifierProvider<AdminTables, List<TableModel>> {
  AdminTablesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminTablesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminTablesHash();

  @$internal
  @override
  AdminTables create() => AdminTables();
}

String _$adminTablesHash() => r'3cec4fdcef12892470e9f6a0fe2511b1e87328c0';

abstract class _$AdminTables extends $AsyncNotifier<List<TableModel>> {
  FutureOr<List<TableModel>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<TableModel>>, List<TableModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<TableModel>>, List<TableModel>>,
              AsyncValue<List<TableModel>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
