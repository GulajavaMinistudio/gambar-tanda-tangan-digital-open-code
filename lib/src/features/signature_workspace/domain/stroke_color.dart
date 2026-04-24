import 'package:equatable/equatable.dart';

/// Value object warna stroke pada signature canvas.
///
/// [name] adalah nama display warna untuk UI.
/// [hexValue] adalah nilai warna ARGB 32-bit (contoh: `0xFF000000`).
class StrokeColor extends Equatable {
  const StrokeColor({required this.name, required this.hexValue});

  final String name;
  final int hexValue;

  @override
  List<Object?> get props => [name, hexValue];
}
