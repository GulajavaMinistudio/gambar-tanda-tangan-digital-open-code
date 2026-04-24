import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';

/// Modal bottom sheet berisi panduan cara pakai singkat (Plan 12, Phase 1).
///
/// Menampilkan 4 langkah penggunaan aplikasi dalam format numbered list.
/// Diakses dari tombol "Lihat Bantuan" pada Support Card di [MainMenuPage].
///
/// Sheet content dibatasi max-width 560dp agar tidak membentang penuh di
/// tablet portrait (REQ-005). Konten di-wrap dalam [SingleChildScrollView]
/// untuk mengantisipasi penambahan langkah di masa depan (REQ-004).
class HelpSheet extends StatelessWidget {
  const HelpSheet({super.key});

  /// Daftar langkah cara pakai — diekstrak sebagai konstanta agar mudah
  /// diperbarui saat konten berubah (RISK-001).
  static const List<String> _steps = [
    'Buka workspace',
    'Gambar tanda tangan',
    'Pilih warna jika perlu',
    'Simpan sebagai JPG atau PNG',
  ];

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
                Text('Bantuan', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text('Cara memakai aplikasi', style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),

                // ── 4 Langkah (TASK-003) ──────────────────────────────────
                for (int i = 0; i < _steps.length; i++)
                  _HelpStep(number: i + 1, label: _steps[i]),

                const SizedBox(height: AppSpacing.xs),

                // ── Close Button ──────────────────────────────────────────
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

// ── Private Widgets ──────────────────────────────────────────────────────────

/// Satu langkah dalam panduan cara pakai (TASK-003).
///
/// Menampilkan nomor urut dalam [CircleAvatar] berwarna [ColorScheme.primary]
/// dan teks langkah di sampingnya menggunakan [ListTile].
/// [contentPadding] diset ke zero agar alignment sejajar dengan konten
/// lain dalam sheet.
class _HelpStep extends StatelessWidget {
  const _HelpStep({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: colorScheme.primary,
        radius: 16,
        child: Text(
          '$number',
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(label, style: textTheme.bodyMedium),
    );
  }
}
