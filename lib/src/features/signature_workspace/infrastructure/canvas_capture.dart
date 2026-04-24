import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../domain/export_format.dart';

/// Menangkap konten canvas dari [RepaintBoundary] ke bytes gambar.
Future<Uint8List?> captureCanvas(
  GlobalKey repaintBoundaryKey,
  ExportFormat format,
  double pixelRatio,
) async {
  try {
    final boundary =
        repaintBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image rawImage = await boundary.toImage(pixelRatio: pixelRatio);

    if (format == ExportFormat.jpg) {
      return _compositeWithWhiteBackground(rawImage);
    }

    final ByteData? byteData = await rawImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    rawImage.dispose();
    return byteData?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}

Future<Uint8List?> _compositeWithWhiteBackground(ui.Image source) async {
  final int width = source.width;
  final int height = source.height;

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  canvas.drawImage(source, ui.Offset.zero, ui.Paint());

  final picture = recorder.endRecording();
  final composited = await picture.toImage(width, height);

  final ByteData? byteData = await composited.toByteData(
    format: ui.ImageByteFormat.png,
  );

  source.dispose();
  composited.dispose();
  picture.dispose();

  return byteData?.buffer.asUint8List();
}