import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';

/// Modal bottom sheet berisi identitas dan informasi singkat aplikasi
/// (Plan 12, Phase 2).
///
/// Menampilkan nama aplikasi, versi, dan deskripsi singkat.
/// Diakses dari tombol "Tentang Aplikasi" pada Support Card di
/// [MainMenuPage].
///
/// Sheet content dibatasi max-width 560dp agar tidak membentang penuh di
/// tablet portrait (REQ-005, TASK-009).
///
/// Versi di-hardcode sebagai [_version] untuk v1 (TASK-008, ASSUMPTION-001).
/// Tidak ada CTA navigasi — hanya informasi dan tombol tutup (REQ-003).
class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  /// Nama aplikasi — diekstrak sebagai konstanta agar mudah diperbarui.
  static const String _appName = 'Tanda Tangan Digital';

  /// Versi aplikasi di-hardcode untuk v1 (ASSUMPTION-001).
  /// Dapat dimigrasi ke `package_info_plus` jika diperlukan.
  static const String _version = 'v1.0.0';

  /// Deskripsi singkat aplikasi sesuai spec (TASK-007d).
  static const String _description =
      'Aplikasi utilitas untuk membuat tanda tangan digital '
      'dengan cepat dan ringan.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────────────
                Text('Tentang Aplikasi', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),

                // ── Nama Aplikasi (TASK-007b) ──────────────────────────────
                Text(_appName, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xs),

                // ── Versi Aplikasi (TASK-007c) ─────────────────────────────
                Text(
                  _version,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // ── Deskripsi Singkat (TASK-007d) ─────────────────────────
                Text(_description, style: theme.textTheme.bodyMedium),

                const SizedBox(height: AppSpacing.xs),

                // ── Close Button (TASK-007f) ───────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
