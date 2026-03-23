// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_management_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(qrManagementApi)
final qrManagementApiProvider = QrManagementApiProvider._();

final class QrManagementApiProvider
    extends
        $FunctionalProvider<QRManagementApi, QRManagementApi, QRManagementApi>
    with $Provider<QRManagementApi> {
  QrManagementApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'qrManagementApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$qrManagementApiHash();

  @$internal
  @override
  $ProviderElement<QRManagementApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QRManagementApi create(Ref ref) {
    return qrManagementApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QRManagementApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QRManagementApi>(value),
    );
  }
}

String _$qrManagementApiHash() => r'2c2c12a9c5e0c99e21e08f0c86ba14a29d4edf82';
