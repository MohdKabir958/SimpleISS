// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_management_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MenuCategories)
final menuCategoriesProvider = MenuCategoriesProvider._();

final class MenuCategoriesProvider
    extends $AsyncNotifierProvider<MenuCategories, List<MenuCategoryModel>> {
  MenuCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuCategoriesHash();

  @$internal
  @override
  MenuCategories create() => MenuCategories();
}

String _$menuCategoriesHash() => r'cc13160bbcc5886a058ade696fc872008245f054';

abstract class _$MenuCategories
    extends $AsyncNotifier<List<MenuCategoryModel>> {
  FutureOr<List<MenuCategoryModel>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<MenuCategoryModel>>,
              List<MenuCategoryModel>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<MenuCategoryModel>>,
                List<MenuCategoryModel>
              >,
              AsyncValue<List<MenuCategoryModel>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(MenuItemAction)
final menuItemActionProvider = MenuItemActionProvider._();

final class MenuItemActionProvider
    extends $AsyncNotifierProvider<MenuItemAction, void> {
  MenuItemActionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuItemActionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuItemActionHash();

  @$internal
  @override
  MenuItemAction create() => MenuItemAction();
}

String _$menuItemActionHash() => r'82b6d50d4dff205e3bfb8ce325280caef960dbf5';

abstract class _$MenuItemAction extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
