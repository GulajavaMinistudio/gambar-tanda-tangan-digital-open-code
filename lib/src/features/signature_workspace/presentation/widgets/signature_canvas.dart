import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../cubit/workspace_cubit.dart';
import '../cubit/workspace_state.dart';
import '../model/stroke_path.dart';

/// Canvas tanda tangan interaktif (TASK-019).
///
/// Menangkap gesture pan dari pengguna dan meneruskannya ke [WorkspaceCubit].
/// Merender semua stroke menggunakan [SignaturePainter].
///
/// [repaintKey] dipegang oleh [_WorkspaceViewState] dan diteruskan ke
/// [RepaintBoundary] agar konten canvas dapat di-capture untuk ekspor
/// pada Plan 11 (TASK-021).
///
/// Layout: [Padding] → [GestureDetector] → [Container] (border + radius)
/// → [RepaintBoundary] → [CustomPaint] (TASK-024).
class SignatureCanvas extends StatelessWidget {
  const SignatureCanvas({super.key, required this.repaintKey});

  /// Key untuk [RepaintBoundary] — digunakan saat capture canvas untuk ekspor
  /// (Plan 11, TASK-021).
  final GlobalKey repaintKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkspaceCubit, WorkspaceState>(
      builder: (context, state) {
        final cubit = context.read<WorkspaceCubit>();

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, // left
            0, // top — instruksi teks sudah punya padding bawahnya sendiri
            AppSpacing.md, // right
            AppSpacing.md, // bottom
          ),
          child: Semantics(
            container: true,
            excludeSemantics: true,
            label: 'Area canvas tanda tangan',
            hint: state.status == WorkspaceStatus.empty
                ? 'Geser jari untuk mulai menggambar tanda tangan'
                : 'Geser jari untuk melanjutkan menggambar tanda tangan',
            child: GestureDetector(
              // TASK-020: teruskan gesture ke cubit.
              onPanStart: (details) => cubit.startStroke(details.localPosition),
              onPanUpdate: (details) =>
                  cubit.updateStroke(details.localPosition),
              onPanEnd: (_) => cubit.endStroke(),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  // TASK-024: BorderRadius design token.
                  borderRadius: AppRadius.card,
                ),
                // TASK-021, TASK-026: Stack — canvas di bawah, placeholder di atas.
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Layer bawah: RepaintBoundary hanya membungkus CustomPaint
                    // agar placeholder TIDAK ikut ter-capture saat ekspor (Plan 11).
                    RepaintBoundary(
                      key: repaintKey,
                      child: CustomPaint(
                        // TASK-022: SignaturePainter — merender semua stroke.
                        painter: SignaturePainter(
                          strokes: state.strokes,
                          currentStroke: state.currentStroke,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    // Layer atas: placeholder hanya tampil saat status empty.
                    // IgnorePointer agar gesture pan tetap diteruskan ke
                    // GestureDetector di luar Container (TASK-025, TASK-026).
                    if (state.status == WorkspaceStatus.empty)
                      const IgnorePointer(child: _CanvasPlaceholder()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Painter ───────────────────────────────────────────────────────────────────

/// Merender seluruh stroke tanda tangan pada [Canvas] (TASK-022).
///
/// Menerima [strokes] (stroke selesai) dan [currentStroke] (sedang digambar).
/// Kedua daftar dirender dalam satu frame untuk tampilan yang mulus.
///
/// Setiap [StrokePath] digambar sebagai [Path] dengan properti:
/// - `style = PaintingStyle.stroke`
/// - `strokeCap = StrokeCap.round` (ujung tumpul)
/// - `strokeJoin = StrokeJoin.round` (sambungan tumpul)
///
/// Untuk stroke berisi satu titik (single tap), digambar sebagai titik
/// lingkaran penuh agar tap tunggal terlihat pada canvas.
class SignaturePainter extends CustomPainter {
  const SignaturePainter({required this.strokes, this.currentStroke});

  final List<StrokePath> strokes;
  final StrokePath? currentStroke;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    final active = currentStroke;
    if (active != null) {
      _drawStroke(canvas, active);
    }
  }

  void _drawStroke(Canvas canvas, StrokePath stroke) {
    if (stroke.points.isEmpty) return;

    // Single tap — gambar titik agar terlihat pada canvas.
    if (stroke.points.length == 1) {
      final dotPaint = Paint()
        ..color = stroke.color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(stroke.points.first, stroke.strokeWidth / 2, dotPaint);
      return;
    }

    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = stroke.strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);

    for (int i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  // TASK-023: shouldRepaint — true jika strokes atau currentStroke berubah.
  @override
  bool shouldRepaint(SignaturePainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.currentStroke != currentStroke;
  }
}

// ── Placeholder ───────────────────────────────────────────────────────────────

/// Placeholder visual yang ditampilkan di atas canvas saat status `empty`
/// (TASK-025).
///
/// Layout: `Center` → `Column` → ikon pensil + teks panduan.
/// Warna: `colorScheme.onSurfaceVariant` agar subtle dan tidak mengganggu.
///
/// Dibungkus [IgnorePointer] oleh caller agar gesture pan tetap diteruskan
/// ke [GestureDetector] di luar [SignatureCanvas].
class _CanvasPlaceholder extends StatelessWidget {
  const _CanvasPlaceholder();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit_outlined, size: 48, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Belum ada tanda tangan pada canvas',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
