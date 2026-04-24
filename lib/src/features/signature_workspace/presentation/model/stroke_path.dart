import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

/// Representasi satu stroke yang digambar pada canvas tanda tangan.
///
/// [points] adalah daftar koordinat yang membentuk garis stroke.
/// [color] adalah warna stroke ini pada saat digambar.
/// [strokeWidth] adalah ketebalan garis dalam logical pixels.
///
/// Immutable: gunakan [copyWith] untuk menghasilkan instance baru dengan
/// field yang diubah.
class StrokePath extends Equatable {
  const StrokePath({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });

  /// Koordinat titik-titik yang membentuk stroke, dalam urutan digambar.
  final List<Offset> points;

  /// Warna stroke ini, ditetapkan saat [WorkspaceCubit.startStroke] dipanggil.
  final Color color;

  /// Ketebalan garis stroke dalam logical pixels.
  final double strokeWidth;

  /// Membuat salinan [StrokePath] dengan field yang dipilih diganti.
  StrokePath copyWith({
    List<Offset>? points,
    Color? color,
    double? strokeWidth,
  }) {
    return StrokePath(
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }

  @override
  List<Object?> get props => [points, color, strokeWidth];
}
