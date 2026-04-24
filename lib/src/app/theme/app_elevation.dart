/// Elevation token constants untuk TTDigital.
///
/// Spec-visual-direction §4.2 menginstruksikan elevasi rendah
/// dan menghindari shadow berat ("Tonal Layering" approach).
/// Nilai ini dipakai pada komponen M3 yang membutuhkan elevasi eksplisit.
///
/// | Token | Nilai | Intent                          |
/// |-------|-------|---------------------------------|
/// | soft  | 1.0   | Kontainer tipis, surface halus  |
/// | card  | 2.0   | Card aktif atau elemen utama    |
///
/// Cara pakai: `Card(elevation: AppElevation.card)`.
abstract final class AppElevation {
  /// 1.0 — kontainer tipis dan surface halus (spec: `elevationSoft`).
  static const double soft = 1.0;

  /// 2.0 — card aktif atau elemen utama.
  static const double card = 2.0;
}
