// Responsive breakpoint definitions untuk TTDigital.
//
// Mengimplementasi kontrak GUD-ARC-004 menggunakan lebar layar sebagai
// penentu kategori device. Lihat NOTE-SPEC-001 di planning doc untuk
// penjelasan deviasi nama dari spec-architecture.

/// Kategori ukuran device berdasarkan lebar layar (dp).
///
/// Klasifikasi mengacu pada breakpoint Material 3 compact/medium:
/// - [smartphone]: lebar `< 600dp` — layout satu kolom, max width penuh
/// - [tablet]: lebar `>= 600dp` — layout satu kolom dengan max width terbatas
///   dan di-center (sesuai §4.4 Responsive Container Contract)
///
/// Cara pakai:
/// ```dart
/// final category = resolveCategory(MediaQuery.sizeOf(context).width);
/// ```
enum DeviceCategory {
  /// Smartphone Android portrait — lebar layar `< 600dp`.
  smartphone,

  /// Tablet Android portrait — lebar layar `>= 600dp`.
  tablet,
}

/// Mengembalikan [DeviceCategory] berdasarkan [screenWidth] dalam dp.
///
/// Breakpoint `600dp` mengikuti Material 3 window size class:
/// - `< 600dp` → compact/smartphone
/// - `>= 600dp` → medium/tablet
///
/// Panggil dengan `MediaQuery.sizeOf(context).width` di dalam widget tree,
/// atau dengan `constraints.maxWidth` di dalam `LayoutBuilder`.
DeviceCategory resolveCategory(double screenWidth) {
  return screenWidth < 600 ? DeviceCategory.smartphone : DeviceCategory.tablet;
}
