import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Spec typography role mapping (spec-visual-direction §4.2) ---
//
// | Spec role        | M3 TextTheme slot   | Font    | Intent                          |
// |------------------|--------------------|---------|---------------------------------|
// | headlineSurface  | headlineMedium     | Manrope | Judul utama surface (menu, save)|
// | titleSection     | titleLarge         | Inter   | Judul card atau section penting |
// | bodyPrimary      | bodyLarge          | Inter   | Isi utama dan helper text       |
// | labelAction      | labelLarge         | Inter   | Teks tombol atau aksi penting   |
// | labelMeta        | labelSmall         | Inter   | Informasi kecil seperti format  |

/// Menyediakan [TextTheme] Material 3 untuk aplikasi TTDigital.
///
/// Skema font mengikuti Design System "Digital Atelier":
/// - **Manrope** ("Editorial voice"): `display` dan `headline` roles —
///   geometrik modern, untuk judul utama dan empty-state yang dramatis.
/// - **Inter** ("Functional voice"): `title`, `body`, dan `label` roles —
///   x-height tinggi, legibilitas maksimal untuk nama dokumen dan teks form.
///
/// Gunakan via [AppTheme.light()] / [AppTheme.dark()] melalui `Theme.of(context)`.
abstract final class AppTypography {
  /// Mengembalikan [TextTheme] lengkap dengan skala M3 standar.
  ///
  /// Ukuran font mengikuti Material 3 type scale baseline (dp/sp):
  /// Display 57/45/36 · Headline 32/28/24 · Title 22/16/14 ·
  /// Body 16/14/12 · Label 14/12/11.
  static TextTheme textTheme() {
    return TextTheme(
      // ── Display — Manrope (Editorial voice) ─────────────────────────────
      // Dipakai untuk empty-state hero dan welcome screen (display-lg effect).
      displayLarge: GoogleFonts.manrope(
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        height: 1.12,
      ),
      displayMedium: GoogleFonts.manrope(
        fontSize: 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.16,
      ),
      displaySmall: GoogleFonts.manrope(
        fontSize: 36,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.22,
      ),

      // ── Headline — Manrope (Editorial voice) ─────────────────────────────
      // headlineMedium == spec role: headlineSurface
      // Dipakai sebagai judul utama surface (main menu, save sheet).
      headlineLarge: GoogleFonts.manrope(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.manrope(
        // spec: headlineSurface — judul utama surface seperti main menu
        // atau save sheet.
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.29,
      ),
      headlineSmall: GoogleFonts.manrope(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.33,
      ),

      // ── Title — Inter (Functional voice) ──────────────────────────────────
      // titleLarge == spec role: titleSection
      // Dipakai sebagai judul card atau section penting.
      titleLarge: GoogleFonts.inter(
        // spec: titleSection — judul card atau section penting.
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.27,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.50,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.10,
        height: 1.43,
      ),

      // ── Body — Inter (Functional voice) ───────────────────────────────────
      // bodyLarge == spec role: bodyPrimary
      // Dipakai untuk isi utama dan helper text.
      bodyLarge: GoogleFonts.inter(
        // spec: bodyPrimary — isi utama dan helper text.
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.50,
        height: 1.50,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.43,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.40,
        height: 1.33,
      ),

      // ── Label — Inter (Functional voice) ──────────────────────────────────
      // labelLarge == spec role: labelAction — teks tombol atau aksi penting.
      // labelSmall == spec role: labelMeta  — informasi kecil, format hint.
      labelLarge: GoogleFonts.inter(
        // spec: labelAction — teks tombol atau aksi penting.
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.10,
        height: 1.43,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.50,
        height: 1.33,
      ),
      labelSmall: GoogleFonts.inter(
        // spec: labelMeta — informasi kecil seperti format hint.
        fontSize: 11,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.50,
        height: 1.45,
      ),
    );
  }
}
