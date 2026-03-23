// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MenuState)
final menuStateProvider = MenuStateFamily._();

final class MenuStateProvider
    extends $AsyncNotifierProvider<MenuState, Map<String, dynamic>> {
  MenuStateProvider._({
    required MenuStateFamily super.from,
    required ({String slug, String tableId}) super.argument,
  }) : super(
         retry: null,
         name: r'menuStateProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$menuStateHash();

  @override
  String toString() {
    return r'menuStateProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  MenuState create() => MenuState();

  @override
  bool operator ==(Object other) {
    return other is MenuStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$menuStateHash() => r'07d16682fc6208ec4b61c91c5b5c964bf9520e51';

final class MenuStateFamily extends $Family
    with
        $ClassFamilyOverride<
          MenuState,
          AsyncValue<Map<String, dynamic>>,
          Map<String, dynamic>,
          FutureOr<Map<String, dynamic>>,
          ({String slug, String tableId})
        > {
  MenuStateFamily._()
    : super(
        retry: null,
        name: r'menuStateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MenuStateProvider call({required String slug, required String tableId}) =>
      MenuStateProvider._(argument: (slug: slug, tableId: tableId), from: this);

  @override
  String toString() => r'menuStateProvider';
}

abstract class _$MenuState extends $AsyncNotifier<Map<String, dynamic>> {
  late final _$args = ref.$arg as ({String slug, String tableId});
  String get slug => _$args.slug;
  String get tableId => _$args.tableId;

  FutureOr<Map<String, dynamic>> build({
    required String slug,
    required String tableId,
  });
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<Map<String, dynamic>>, Map<String, dynamic>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Map<String, dynamic>>,
                Map<String, dynamic>
              >,
              AsyncValue<Map<String, dynamic>>,
              Object?,
              Object?
            >;
    element.handleCreate(
      ref,
      () => build(slug: _$args.slug, tableId: _$args.tableId),
    );
  }
}
