import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/responsive/responsive_container.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../di/service_locator.dart';
import '../application/save_signature_use_case.dart';
import 'cubit/workspace_cubit.dart';
import 'widgets/action_row.dart';
import 'widgets/inline_status_region.dart';
import 'widgets/signature_canvas.dart';

/// Surface utama aplikasi — tempat pengguna menggambar tanda tangan.
///
/// Menyediakan [BlocProvider] untuk [WorkspaceCubit] bagi seluruh sub-tree.
/// Diakses via [AppRoutes.workspace] dari [MainMenuPage].
///
/// Layout: [Scaffold] → [SafeArea] → [ResponsiveContainer] (max 840dp tablet)
/// → [Column] berisi ActionRow, instruksi, Canvas (Expanded), InlineStatusRegion.
class SignatureWorkspacePage extends StatelessWidget {
  const SignatureWorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkspaceCubit(
        clearCanvasUseCase: WorkspaceServiceLocator.clearCanvasUseCase,
      ),
      child: const _WorkspaceView(),
    );
  }
}

/// View layer workspace — dikonsumsi dari [BlocProvider] yang disediakan
/// oleh [SignatureWorkspacePage].
///
/// Widget ini dipisah agar [BlocProvider] sebagai ancestor dan subtree
/// dapat mengakses cubit via [context.read] / [context.watch].
///
/// Menggunakan [StatefulWidget] agar [_repaintKey] stabil lintas rebuild
/// dan dapat diteruskan ke [SignatureCanvas] untuk ekspor (Plan 11).
class _WorkspaceView extends StatefulWidget {
  const _WorkspaceView();

  @override
  State<_WorkspaceView> createState() => _WorkspaceViewState();
}

class _WorkspaceViewState extends State<_WorkspaceView> {
  /// Key untuk [RepaintBoundary] di dalam [SignatureCanvas].
  /// Diinisialisasi sekali di sini agar stabil lintas rebuild (TASK-021).
  final GlobalKey _repaintKey = GlobalKey();

  /// Use case simpan — di-lazy-init pada build pertama karena [ImageExporterImpl]
  /// memerlukan [MediaQuery.devicePixelRatioOf] yang hanya tersedia saat build.
  SaveSignatureUseCase? _saveUseCase;

  SaveSignatureUseCase _getOrCreateSaveUseCase(BuildContext context) {
    if (_saveUseCase != null) return _saveUseCase!;

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    _saveUseCase = const WorkspaceServiceLocator().buildSaveUseCase(
      repaintKey: _repaintKey,
      pixelRatio: pixelRatio,
    );
    return _saveUseCase!;
  }

  @override
  Widget build(BuildContext context) {
    final saveUseCase = _getOrCreateSaveUseCase(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Tanda Tangan'),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          surface: ResponsiveSurface.workspace,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Action Row — TASK-027 s.d. 031, updated Plan 11 TASK-019.
              ActionRow(saveUseCase: saveUseCase),
              // Instruction text (REQ-013).
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  'Tulis tanda tangan Anda pada area di bawah',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              // Canvas — TASK-019 s.d. 024.
              Expanded(child: SignatureCanvas(repaintKey: _repaintKey)),
              // Inline Status Region — TASK-032 s.d. 034.
              const InlineStatusRegion(),
            ],
          ),
        ),
      ),
    );
  }
}
