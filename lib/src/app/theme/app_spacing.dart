/// Spacing token constants untuk TTDigital.
///
/// Semua nilai dalam logical pixels (dp/sp), sesuai
/// spec-visual-direction §4.2 Design Token Contract:
///
/// | Token | Nilai | Intent                    |
/// |-------|-------|---------------------------|
/// | xs    | 8dp   | Jarak sangat rapat         |
/// | sm    | 12dp  | Jarak komponen kecil       |
/// | md    | 16dp  | Jarak standar surface      |
/// | lg    | 24dp  | Jarak antar section utama  |
/// | xl    | 32dp  | Jarak hero atau section besar |
///
/// Cara pakai: `SizedBox(height: AppSpacing.md)`
/// atau `EdgeInsets.all(AppSpacing.lg)`.
abstract final class AppSpacing {
  /// 8dp — jarak sangat rapat (spec: `spaceXs`).
  static const double xs = 8.0;

  /// 12dp — jarak komponen kecil (spec: `spaceSm`).
  static const double sm = 12.0;

  /// 16dp — jarak standar surface (spec: `spaceMd`).
  static const double md = 16.0;

  /// 24dp — jarak antar section utama (spec: `spaceLg`).
  static const double lg = 24.0;

  /// 32dp — jarak hero atau section besar (spec: `spaceXl`).
  static const double xl = 32.0;
}
