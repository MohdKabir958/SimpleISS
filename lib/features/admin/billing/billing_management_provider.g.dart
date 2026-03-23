// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_management_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ActiveSessions)
final activeSessionsProvider = ActiveSessionsProvider._();

final class ActiveSessionsProvider
    extends $AsyncNotifierProvider<ActiveSessions, List<SessionModel>> {
  ActiveSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeSessionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeSessionsHash();

  @$internal
  @override
  ActiveSessions create() => ActiveSessions();
}

String _$activeSessionsHash() => r'0bbc562abe82b30fc001b7275a666ecc426e324f';

abstract class _$ActiveSessions extends $AsyncNotifier<List<SessionModel>> {
  FutureOr<List<SessionModel>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<SessionModel>>, List<SessionModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<SessionModel>>, List<SessionModel>>,
              AsyncValue<List<SessionModel>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
