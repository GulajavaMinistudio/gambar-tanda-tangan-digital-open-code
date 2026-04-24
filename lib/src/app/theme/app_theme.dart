import 'package:flutter/material.dart';

import 'app_color_scheme.dart';
import 'app_elevation.dart';
import 'app_radius.dart';
import 'app_typography.dart';

/// Menyediakan [ThemeData] Material 3 lengkap untuk aplikasi TTDigital.
///
/// Menggabungkan seluruh token dan sistem visual dari:
/// - [AppColorScheme] — color roles untuk light dan dark
/// - [AppTypography]  — typography scale Manrope + Inter
/// - [AppRadius]      — radius token per komponen
/// - [AppElevation]   — elevation token rendah (Tonal Layering)
///
/// Penggunaan di [MaterialApp]:
/// ```dart
/// MaterialApp(
///   theme:      AppTheme.light(),
///   darkTheme:  AppTheme.dark(),
///   themeMode:  ThemeMode.system,
/// )
/// ```
///
/// Widget tidak boleh mengakses token ini secara langsung — selalu
/// gunakan `Theme.of(context)` sesuai REQ-VIS-008.
abstract final class AppTheme {
  /// [ThemeData] light mode — primary hijau brand, secondary coral.
  static ThemeData light() => _buildTheme(colorScheme: AppColorScheme.light());

  /// [ThemeData] dark mode — tonal derivasi otomatis dari seed hijau.
  static ThemeData dark() => _buildTheme(colorScheme: AppColorScheme.dark());

  // ---------------------------------------------------------------------------
  // Private builder — hindari duplikasi antara light dan dark.
  // Semua perbedaan visual dikapsulasi pada [ColorScheme] yang diinjeksikan.
  // ---------------------------------------------------------------------------

  static ThemeData _buildTheme({required ColorScheme colorScheme}) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // ── Typography ────────────────────────────────────────────────────────
      textTheme: AppTypography.textTheme(),

      // ── Card — radius 14dp, elevasi 2.0, margin nol (diatur per widget) ──
      cardTheme: const CardThemeData(
        elevation: AppElevation.card,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        margin: EdgeInsets.zero,
      ),

      // ── Bottom Sheet — radius 22dp, elevasi 1.0 ───────────────────────────
      // clipBehavior HARDEDGE agar konten tidak bocor keluar radius.
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: AppElevation.soft,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.sheet),
        clipBehavior: Clip.hardEdge,
      ),

      // ── AppBar — tranasparent/surface, tanpa elevation berlebih ───────────
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: AppElevation.soft,
        scrolledUnderElevation: AppElevation.soft,
        centerTitle: false,
      ),

      // ── ElevatedButton — radius 12dp, elevasi 2.0 ────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: AppElevation.card,
        ),
      ),
    );
  }
}
