import 'package:flutter/material.dart';

/// Radius token constants untuk TTDigital.
///
/// Nilai dipilih dari rentang spec-visual-direction §4.2
/// Design Token Contract:
///
/// | Token  | Nilai | Spec range    | Intent                        |
/// |--------|-------|---------------|-------------------------------|
/// | card   | 14dp  | 12–16dp       | Card dan container ringan     |
/// | sheet  | 22dp  | 20–24dp       | Bottom sheet atau dialog      |
/// | button | 12dp  | —             | Tombol aksi                   |
///
/// Cara pakai: `decoration: BoxDecoration(borderRadius: AppRadius.card)`
/// atau `shape: RoundedRectangleBorder(borderRadius: AppRadius.sheet)`.
abstract final class AppRadius {
  /// 14dp — card dan container ringan (spec: `radiusCard`, range 12–16dp).
  static const BorderRadius card = BorderRadius.all(Radius.circular(14.0));

  /// 22dp — bottom sheet atau dialog modern (spec: `radiusSheet`, range 20–24dp).
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(22.0));

  /// 12dp — tombol aksi.
  static const BorderRadius button = BorderRadius.all(Radius.circular(12.0));
}
