import 'package:flutter/material.dart';

// --- Brand color constants (private to this file) ---

// Primary brand: forest green — identitas produk dan elemen utama.
const _kPrimaryBrand = Color(0xFF005232);

// Accent warm: oranye-koral — aksen sekunder, highlight, dan emphasis CTA.
const _kAccentWarm = Color(0xFFa43c12);

// Accent warm (dark mode): versi lebih terang agar kontras di atas surface gelap.
const _kAccentWarmDark = Color(0xFFFFAA80);

// Surface light: putih-abu ringan — stage visual utama pada light theme.
const _kSurfaceLight = Color(0xFFf8f9fa);

/// Menyediakan [ColorScheme] Material 3 untuk light dan dark theme,
/// selaras dengan arah visual "Digital Atelier".
///
/// - Light: di-seed dari hijau brand (#005232) dengan secondary coral (#a43c12).
/// - Dark: di-seed dari warna yang sama dengan [Brightness.dark] dan
///   role secondary yang disesuaikan untuk legibilitas di atas surface gelap.
///
/// Gunakan via [AppTheme.light()] dan [AppTheme.dark()] — jangan panggil
/// langsung dari widget.
abstract final class AppColorScheme {
  /// Light [ColorScheme] dengan primary green dan secondary warm coral.
  static ColorScheme light() {
    return ColorScheme.fromSeed(seedColor: _kPrimaryBrand).copyWith(
      primary: _kPrimaryBrand,
      onPrimary: Colors.white,
      secondary: _kAccentWarm,
      onSecondary: Colors.white,
      surface: _kSurfaceLight,
    );
  }

  /// Dark [ColorScheme] dengan tonal derivasi otomatis dari seed,
  /// secondary di-override ke versi coral yang lebih terang.
  static ColorScheme dark() {
    return ColorScheme.fromSeed(
      seedColor: _kPrimaryBrand,
      brightness: Brightness.dark,
    ).copyWith(secondary: _kAccentWarmDark);
  }
}

/// Alias semantik warna yang tidak ter-mapping langsung ke slot built-in
/// Material 3 [ColorScheme], sesuai spec-visual-direction §4.2
/// Design Token Contract.
///
/// Seluruh alias didelegasikan ke M3 color role resmi sehingga
/// tetap adaptif pada light/dark mode secara otomatis.
///
/// Cara akses: `Theme.of(context).colorScheme.textSecondary`
extension AppColorSchemeX on ColorScheme {
  /// Teks deskripsi, helper text, dan informasi sekunder.
  ///
  /// Spec role: `textSecondary` → M3: [onSurfaceVariant].
  Color get textSecondary => onSurfaceVariant;

  /// Pemisah halus dan border ringan (misal: canvas frame, divider).
  ///
  /// Spec role: `outlineSubtle` → M3: [outlineVariant].
  Color get outlineSubtle => outlineVariant;

  /// Latar card, dialog, dan canvas frame — surface paling terang.
  ///
  /// Spec role: `surfaceBase` → M3: [surfaceContainerLowest].
  Color get surfaceBase => surfaceContainerLowest;
}
