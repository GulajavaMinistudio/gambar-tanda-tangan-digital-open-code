import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../application/gateways/image_exporter.dart';
import 'canvas_capture.dart';
import '../domain/export_format.dart';

/// Implementasi konkret [ImageExporter] menggunakan [captureCanvas].
///
/// Menangkap konten canvas dari [RepaintBoundary] yang ditandai dengan
/// [repaintBoundaryKey] dan mengembalikan bytes gambar sesuai [format].
///
/// [pixelRatio] dikonfigurasi saat konstruksi berdasarkan device pixel ratio
/// aktif (TASK-014, GUD-CAN-001).
class ImageExporterImpl implements ImageExporter {
  const ImageExporterImpl({
    required this.repaintBoundaryKey,
    required this.pixelRatio,
  });

  /// Key untuk [RepaintBoundary] target canvas.
  final GlobalKey repaintBoundaryKey;

  /// Device pixel ratio untuk resolusi capture.
  final double pixelRatio;

  @override
  Future<List<int>> exportCanvas({required ExportFormat format}) async {
    final Uint8List? bytes = await captureCanvas(
      repaintBoundaryKey,
      format,
      pixelRatio,
    );
    if (bytes == null) {
      throw Exception('Canvas capture gagal — RepaintBoundary tidak tersedia.');
    }
    return bytes;
  }
}
