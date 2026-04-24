import 'package:permission_handler/permission_handler.dart' as ph;

import '../application/gateways/permission_gateway.dart';

/// Implementasi konkret [PermissionGateway] berbasis [permission_handler].
///
/// Menggunakan constructor injection untuk [getSdkInt], [checkPermission],
/// dan [requestPermission] agar class ini dapat diuji secara unit tanpa
/// mengandalkan platform channel sungguhan (CON-ARC-003, DIP).
///
/// Contoh produksi:
/// ```dart
/// PermissionGatewayImpl(
///   getSdkInt: () async =>
///       (await DeviceInfoPlugin().androidInfo).version.sdkInt,
///   checkPermission: (permission) => permission.status,
///   requestPermission: (permission) => permission.request(),
/// )
/// ```
class PermissionGatewayImpl implements PermissionGateway {
  const PermissionGatewayImpl({
    required Future<int> Function() getSdkInt,
    required Future<ph.PermissionStatus> Function(ph.Permission)
    checkPermission,
    required Future<ph.PermissionStatus> Function(ph.Permission)
    requestPermission,
  }) : _getSdkInt = getSdkInt,
       _checkPermission = checkPermission,
       _requestPermission = requestPermission;

  final Future<int> Function() _getSdkInt;
  final Future<ph.PermissionStatus> Function(ph.Permission) _checkPermission;
  final Future<ph.PermissionStatus> Function(ph.Permission) _requestPermission;

  // API 29+ memberlakukan scoped storage — create own media tidak butuh
  // izin penyimpanan luas (REQ-002, REQ-003).
  static const int _scopedStorageApiLevel = 29;

  /// Mengecek status izin penyimpanan tanpa menampilkan dialog ke user.
  ///
  /// - API 29+: langsung [PermissionStatus.granted] (REQ-002, REQ-003).
  /// - API 21-28: cek `Permission.storage` via [_checkPermission] (REQ-001).
  @override
  Future<PermissionStatus> checkSavePermission() async {
    final sdkInt = await _getSdkInt();
    if (sdkInt >= _scopedStorageApiLevel) {
      return PermissionStatus.granted;
    }
    final status = await _checkPermission(ph.Permission.storage);
    return _mapStatus(status);
  }

  /// Meminta izin penyimpanan kepada sistem operasi.
  ///
  /// - API 29+: langsung [PermissionStatus.granted] tanpa dialog (REQ-002, REQ-003).
  /// - API 21-28: tampilkan dialog permission via [_requestPermission] (REQ-001).
  ///   Detect permanently denied agar caller bisa arahkan user ke Settings.
  @override
  Future<PermissionStatus> requestSavePermission() async {
    final sdkInt = await _getSdkInt();
    if (sdkInt >= _scopedStorageApiLevel) {
      return PermissionStatus.granted;
    }
    final status = await _requestPermission(ph.Permission.storage);
    return _mapStatus(status);
  }

  /// Memetakan [ph.PermissionStatus] dari permission_handler ke domain enum.
  PermissionStatus _mapStatus(ph.PermissionStatus status) {
    return switch (status) {
      ph.PermissionStatus.granted => PermissionStatus.granted,
      ph.PermissionStatus.permanentlyDenied =>
        PermissionStatus.permanentlyDenied,
      _ => PermissionStatus.denied,
    };
  }
}
