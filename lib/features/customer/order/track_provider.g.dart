// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'track_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OrderTrack)
final orderTrackProvider = OrderTrackProvider._();

final class OrderTrackProvider
    extends $AsyncNotifierProvider<OrderTrack, List<OrderModel>> {
  OrderTrackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'orderTrackProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$orderTrackHash();

  @$internal
  @override
  OrderTrack create() => OrderTrack();
}

String _$orderTrackHash() => r'72b7a689b64c7147d04bcb87d1bb1afbda846262';

abstract class _$OrderTrack extends $AsyncNotifier<List<OrderModel>> {
  FutureOr<List<OrderModel>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<OrderModel>>, List<OrderModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<OrderModel>>, List<OrderModel>>,
              AsyncValue<List<OrderModel>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
