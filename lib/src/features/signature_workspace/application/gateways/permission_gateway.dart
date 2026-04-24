/// Status hasil pengecekan atau permintaan izin penyimpanan.
enum PermissionStatus { granted, denied, permanentlyDenied }

/// Port (abstraksi) untuk pengecekan dan permintaan izin penyimpanan.
///
/// Implementasi nyata ada di infrastructure layer (permission_handler adapter).
/// Use case hanya berinteraksi melalui interface ini — tidak bergantung pada
/// detail platform (CON-ARC-003).
abstract class PermissionGateway {
  /// Mengecek status izin penyimpanan saat ini **tanpa** meminta izin.
  Future<PermissionStatus> checkSavePermission();

  /// Meminta izin penyimpanan kepada sistem operasi.
  ///
  /// Dipanggil hanya jika [checkSavePermission] tidak mengembalikan [PermissionStatus.granted]
  /// (REQ-FLW-004).
  Future<PermissionStatus> requestSavePermission();
}
