// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(KitchenAuthState)
final kitchenAuthStateProvider = KitchenAuthStateProvider._();

final class KitchenAuthStateProvider
    extends $AsyncNotifierProvider<KitchenAuthState, Map<String, dynamic>?> {
  KitchenAuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenAuthStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenAuthStateHash();

  @$internal
  @override
  KitchenAuthState create() => KitchenAuthState();
}

String _$kitchenAuthStateHash() => r'06b87f1982d877f1cd26040ee0a76fc0044d7ebe';

abstract class _$KitchenAuthState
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
