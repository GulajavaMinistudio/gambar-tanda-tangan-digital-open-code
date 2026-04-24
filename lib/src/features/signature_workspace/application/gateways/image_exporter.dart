import '../../domain/export_format.dart';

/// Port (abstraksi) untuk mengekspor canvas tanda tangan ke bytes gambar.
///
/// Implementasi nyata ada di infrastructure layer yang menangkap konten
/// canvas Flutter (`RepaintBoundary` + `toImage()`) menjadi raster bytes.
/// Use case hanya berinteraksi melalui interface ini — tidak bergantung pada
/// detail rendering atau platform (CON-ARC-003).
abstract class ImageExporter {
  /// Mengekspor canvas ke [List<int>] bytes sesuai [format].
  ///
  /// Melempar exception jika capture gagal — use case bertanggung jawab
  /// menangkap dan menerjemahkan ke [SaveFailureReason.unknownFailure].
  Future<List<int>> exportCanvas({required ExportFormat format});
}
