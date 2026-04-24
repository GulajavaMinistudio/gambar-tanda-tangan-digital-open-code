import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../application/save_signature_use_case.dart';
import '../cubit/workspace_cubit.dart';
import '../cubit/workspace_state.dart';
import 'color_picker_sheet.dart';
import 'save_signature_sheet.dart';

/// Action row dengan tiga tombol aksi canvas (TASK-027).
///
/// Layout: satu baris — Ganti Warna di kiri, Simpan + Hapus di kanan.
/// Di-rebuild hanya ketika [WorkspaceStatus] atau [WorkspaceState.activeColor]
/// berubah (TASK-031).
///
/// - **Ganti Warna**: selalu aktif. Membuka [ColorPickerSheet] untuk memilih
///   warna stroke berikutnya (Plan 10, TASK-009).
/// - **Simpan**: aktif saat `dirty | saveSuccess | saveFailure`. Stub SnackBar
///   sampai Plan 11 tersedia (TASK-029).
/// - **Hapus**: aktif saat `dirty | saveSuccess | saveFailure`. Menampilkan
///   konfirmasi dialog sebelum clear (TASK-030).
class ActionRow extends StatelessWidget {
  const ActionRow({super.key, required this.saveUseCase});

  /// Use case simpan — diteruskan ke [SaveSignatureSheet].
  final SaveSignatureUseCase saveUseCase;

  // ── Helper ────────────────────────────────────────────────────────────────

  /// True ketika canvas memiliki konten dan aksi Simpan/Hapus boleh dijalankan.
  static bool _canvasActive(WorkspaceStatus status) =>
      status == WorkspaceStatus.dirty ||
      status == WorkspaceStatus.saveSuccess ||
      status == WorkspaceStatus.saveFailure;

  // ── Handlers ──────────────────────────────────────────────────────────────

  // TASK-009: Cubit di-capture sebelum gap async agar aman digunakan di dalam
  // callback onColorSelected yang dipanggil dari dalam sheet.
  void _onGantiWarna(BuildContext context, Color currentColor) {
    final cubit = context.read<WorkspaceCubit>();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ColorPickerSheet(
        currentColor: currentColor,
        onColorSelected: cubit.changeColor,
      ),
    );
  }

  void _onSimpan(BuildContext context) {
    // TASK-019: Buka save dialog sheet.
    final cubit = context.read<WorkspaceCubit>();
    cubit.openSaveDialog();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) =>
          SaveSignatureSheet(cubit: cubit, saveUseCase: saveUseCase),
    ).whenComplete(() {
      // TASK-020: Pastikan closeSaveDialog() dipanggil jika sheet dismiss
      // tanpa aksi Simpan/Batal (misal: programmatic pop).
      if (cubit.state.status == WorkspaceStatus.saveDialogOpen) {
        cubit.closeSaveDialog();
      }
    });
  }

  Future<void> _onHapus(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus tanda tangan?'),
        content: const Text(
          'Canvas akan dikosongkan. Tanda tangan yang belum disimpan '
          'tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    // Periksa context.mounted setelah async gap (TASK-030).
    if (confirmed == true && context.mounted) {
      context.read<WorkspaceCubit>().clearCanvas();
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      // TASK-031: Rebuild hanya ketika status atau activeColor berubah.
      buildWhen: (prev, curr) =>
          prev.status != curr.status || prev.activeColor != curr.activeColor,
      builder: (context, state) {
        final active = _canvasActive(state.status);
        final colorButton = TextButton.icon(
          icon: Icon(Icons.color_lens_outlined, color: state.activeColor),
          label: const Text('Warna'),
          onPressed: () => _onGantiWarna(context, state.activeColor),
        );
        final saveButton = TextButton.icon(
          icon: const Icon(Icons.save_outlined),
          label: const Text('Simpan'),
          onPressed: active ? () => _onSimpan(context) : null,
        );
        final deleteButton = TextButton.icon(
          icon: Icon(
            Icons.delete_outline,
            color: active ? Theme.of(context).colorScheme.error : null,
          ),
          label: Text(
            'Hapus',
            style: active
                ? TextStyle(color: Theme.of(context).colorScheme.error)
                : null,
          ),
          onPressed: active ? () => _onHapus(context) : null,
        );

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 380;

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: Alignment.centerLeft, child: colorButton),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [saveButton, deleteButton],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  colorButton,
                  const Spacer(),
                  saveButton,
                  const SizedBox(width: AppSpacing.xs),
                  deleteButton,
                ],
              );
            },
          ),
        );
      },
    );
  }
}
