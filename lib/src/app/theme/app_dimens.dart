import 'package:flutter_screenutil/flutter_screenutil.dart';

// Token ukuran dari AppTypography — dipakai sebagai referensi nilai:
//
// | Slot           | Ukuran | AppDimens alias |
// |----------------|--------|-----------------|
// | labelSmall     | 11sp   | fontXs          |
// | bodySmall      | 12sp   | fontSm          |
// | bodyMedium     | 14sp   | fontMd          |
// | bodyLarge      | 16sp   | fontLg          |
// | titleLarge     | 22sp   | fontXl          |
//
// | AppRadius token | Nilai | AppDimens alias |
// |-----------------|-------|-----------------|
// | button          | 12dp  | radiusButton    |
// | card            | 14dp  | radiusCard      |
// | sheet           | 22dp  | radiusSheet     |

/// Scaled design tokens berbasis [ScreenUtil] untuk TTDigital.
///
/// **Aturan penggunaan**:
/// - Ini adalah **satu-satunya** file yang boleh mengakses [ScreenUtil]
///   extensions (`.sp`, `.r`). Widget tidak boleh memanggil `.sp()` atau
///   `.r()` secara langsung — selalu gunakan token dari class ini.
/// - Hanya gunakan untuk **font size** (`.sp`) dan **radius** (`.r`).
///   Structural layout menggunakan `LayoutBuilder`/`MediaQuery`.
///
/// **Syarat**: [ScreenUtilInit] harus aktif di widget tree sebelum nilai
/// ini diakses (dipenuhi oleh [App] di `app.dart`).
///
/// Cara pakai:
/// ```dart
/// Text('Hello', style: TextStyle(fontSize: AppDimens.fontLg))
/// Container(decoration: BoxDecoration(
///   borderRadius: BorderRadius.circular(AppDimens.radiusCard),
/// ))
/// ```
abstract final class AppDimens {
  // ── Font tokens (sp) ─────────────────────────────────────────────────────
  // Nilai base sesuai Typography scale di app_typography.dart.
  // ScreenUtil menskalakan nilai ini relatif terhadap design size 360×800.

  /// 11sp — label kecil / informasi meta (spec: `labelSmall` / `labelMeta`).
  static double get fontXs => 11.sp;

  /// 12sp — teks tubuh kecil dan label medium (spec: `bodySmall`).
  static double get fontSm => 12.sp;

  /// 14sp — teks tubuh standar dan label aksi (spec: `bodyMedium`, `labelAction`).
  static double get fontMd => 14.sp;

  /// 16sp — teks tubuh utama (spec: `bodyPrimary` / `bodyLarge`).
  static double get fontLg => 16.sp;

  /// 22sp — judul section penting (spec: `titleSection` / `titleLarge`).
  static double get fontXl => 22.sp;

  // ── Radius tokens (r) ────────────────────────────────────────────────────
  // Nilai base selarasa dengan AppRadius — AppDimens menyediakan versi scaled.

  /// 12r — radius tombol aksi (selaras dengan [AppRadius.button]).
  static double get radiusButton => 12.r;

  /// 14r — radius card dan container (selaras dengan [AppRadius.card]).
  static double get radiusCard => 14.r;

  /// 22r — radius bottom sheet dan dialog (selaras dengan [AppRadius.sheet]).
  static double get radiusSheet => 22.r;
}
