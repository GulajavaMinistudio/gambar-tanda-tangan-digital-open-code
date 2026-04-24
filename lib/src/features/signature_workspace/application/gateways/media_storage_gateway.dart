import '../../domain/export_format.dart';

/// Hasil operasi simpan gambar ke media storage.
class StorageResult {
  const StorageResult({
    required this.finalFileName,
    required this.outputFormat,
    required this.resultUri,
  });

  /// Nama file final (sudah termasuk suffix collision jika ada).
  final String finalFileName;

  /// Format output gambar yang tersimpan.
  final ExportFormat outputFormat;

  /// URI file yang tersimpan di perangkat (misal content URI di Android).
  final String resultUri;
}

/// Port (abstraksi) untuk interaksi dengan penyimpanan media perangkat.
///
/// Implementasi nyata ada di infrastructure layer (MediaStore adapter).
/// Use case hanya berinteraksi melalui interface ini — tidak bergantung pada
/// detail platform (CON-ARC-003).
abstract class MediaStorageGateway {
  /// Mengecek apakah file dengan [fullName] sudah ada di storage.
  ///
  /// [fullName] adalah nama file lengkap termasuk ekstensi,
  /// contoh: `tandatangan.jpg`.
  Future<bool> fileExists(String fullName);

  /// Menyimpan [bytes] gambar ke media storage.
  ///
  /// - [fileName]: nama file tanpa ekstensi (sudah disanitasi).
  /// - [extension]: ekstensi file termasuk titik (contoh `.jpg`).
  /// - [bytes]: raw bytes gambar hasil export canvas.
  /// - [mimeType]: MIME type gambar (contoh `image/jpeg`).
  ///
  /// Melempar exception jika operasi gagal — use case harus menangkap
  /// dan menerjemahkan ke [SaveFailureReason] yang sesuai.
  Future<StorageResult> saveImage({
    required String fileName,
    required String extension,
    required List<int> bytes,
    required String mimeType,
  });
}
