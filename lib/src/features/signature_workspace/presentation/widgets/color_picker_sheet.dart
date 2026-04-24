import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../domain/color_preset_catalog.dart';

/// Modal bottom sheet untuk memilih warna stroke canvas (Plan 10).
///
/// Menampilkan header, grid 22 warna preset, dan tombol tutup.
/// Warna yang dipilih akan diteruskan melalui [onColorSelected] dan
/// hanya berlaku untuk stroke berikutnya (CON-CAN-001).
///
/// [currentColor] — warna aktif yang sedang digunakan.
/// [onColorSelected] — callback yang dipanggil saat pengguna memilih warna.
///
/// Sheet content dibatasi max-width 560dp agar tidak membentang penuh
/// di tablet portrait (REQ-006).
class ColorPickerSheet extends StatelessWidget {
  const ColorPickerSheet({
    super.key,
    required this.currentColor,
    required this.onColorSelected,
  });

  final Color currentColor;
  final ValueChanged<Color> onColorSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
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
              // ── Header ──────────────────────────────────────────────────
              Text('Pilih Warna', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Warna baru berlaku untuk goresan berikutnya',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Color Grid (TASK-004 s/d TASK-008) ──────────────────────
              // Menggunakan Wrap agar item mengalir natural tanpa scroll.
              // Setiap _ColorCircle berukuran 48×48dp (tap target) dengan
              // lingkaran visual 40×40dp di dalamnya.
              Wrap(
                children: ColorPresetCatalog.presets.map((preset) {
                  final color = Color(preset.hexValue);
                  return _ColorCircle(
                    color: color,
                    colorName: preset.name,
                    isActive: color == currentColor,
                    onTap: () {
                      onColorSelected(color);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xs),

              // ── Close Button ─────────────────────────────────────────────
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
    );
  }
}

// ── Private Widgets ──────────────────────────────────────────────────────────

/// Satu item lingkaran warna dalam grid color picker (TASK-006).
///
/// Ukuran tap target 48×48dp (aksesibilitas), lingkaran visual 40×40dp.
/// Jika [isActive], tampilkan border tebal [colorScheme.primary] + ikon
/// centang di tengah (TASK-007).
class _ColorCircle extends StatelessWidget {
  const _ColorCircle({
    required this.color,
    required this.colorName,
    required this.isActive,
    required this.onTap,
  });

  // Ukuran tap target minimum sesuai aksesibilitas (WCAG 2.1 §2.5.5).
  static const double _tapSize = 48;
  // Ukuran lingkaran visual (TASK-006 spec).
  static const double _circleSize = 40;
  // Tebal border saat aktif (TASK-007 spec: 2–3dp).
  static const double _activeBorderWidth = 3;
  // Tebal border saat tidak aktif — pemisah visual dari background.
  static const double _inactiveBorderWidth = 1;

  final Color color;
  final String colorName;
  final bool isActive;
  final VoidCallback onTap;

  /// Menentukan warna ikon check agar kontras dengan background lingkaran.
  Color _contrastColor() {
    return color.computeLuminance() > 0.5
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: isActive ? '$colorName, dipilih' : colorName,
      button: true,
      child: SizedBox(
        width: _tapSize,
        height: _tapSize,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_tapSize / 2),
          child: Center(
            child: Container(
              width: _circleSize,
              height: _circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: isActive
                    ? Border.all(
                        color: colorScheme.primary,
                        width: _activeBorderWidth,
                      )
                    : Border.all(
                        color: colorScheme.outlineVariant,
                        width: _inactiveBorderWidth,
                      ),
              ),
              child: isActive
                  ? Icon(Icons.check, color: _contrastColor(), size: 20)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
