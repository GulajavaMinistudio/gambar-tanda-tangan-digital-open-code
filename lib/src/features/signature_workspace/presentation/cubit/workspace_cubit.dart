import 'package:flutter/painting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/clear_canvas_use_case.dart';
import '../model/stroke_path.dart';
import 'workspace_state.dart';

/// Ketebalan stroke default, dalam logical pixels (ASSUMPTION-001).
/// v1 tidak menyediakan pengaturan ketebalan oleh pengguna.
const double _kDefaultStrokeWidth = 3.0;

/// Cubit untuk mengelola state [SignatureWorkspacePage].
///
/// Meng-emit [WorkspaceState] yang immutable. Initial state adalah canvas
/// kosong dengan warna aktif hitam ([WorkspaceStatus.empty]).
///
/// State machine:
/// [WorkspaceStatus.empty] → [WorkspaceStatus.dirty] →
/// [WorkspaceStatus.saveDialogOpen] → [WorkspaceStatus.saving] →
/// [WorkspaceStatus.saveSuccess] / [WorkspaceStatus.saveFailure]
class WorkspaceCubit extends Cubit<WorkspaceState> {
  WorkspaceCubit({
    ClearCanvasUseCase clearCanvasUseCase = const ClearCanvasUseCase(),
  }) : _clearCanvasUseCase = clearCanvasUseCase,
       super(const WorkspaceState.initial());

  final ClearCanvasUseCase _clearCanvasUseCase;

  // ── Drawing ──────────────────────────────────────────────────────────────

  /// Memulai stroke baru dengan warna aktif saat ini (TASK-005).
  ///
  /// Membuat [StrokePath] baru dan menetapkannya sebagai [WorkspaceState.currentStroke].
  void startStroke(Offset point) {
    final newStroke = StrokePath(
      points: [point],
      color: state.activeColor,
      strokeWidth: _kDefaultStrokeWidth,
    );
    emit(state.copyWith(currentStroke: () => newStroke));
  }

  /// Menambahkan titik ke stroke yang sedang aktif (TASK-006).
  ///
  /// Diabaikan jika tidak ada [WorkspaceState.currentStroke] aktif.
  void updateStroke(Offset point) {
    final current = state.currentStroke;
    if (current == null) return;

    // Buat list baru untuk menjamin immutability state.
    final updatedStroke = current.copyWith(
      points: List<Offset>.of(current.points)..add(point),
    );
    emit(state.copyWith(currentStroke: () => updatedStroke));
  }

  /// Mengakhiri stroke aktif dan memindahkannya ke daftar stroke selesai (TASK-007).
  ///
  /// Menetapkan status ke [WorkspaceStatus.dirty].
  /// Diabaikan jika tidak ada [WorkspaceState.currentStroke] aktif.
  void endStroke() {
    final current = state.currentStroke;
    if (current == null) return;

    emit(
      state.copyWith(
        strokes: List<StrokePath>.of(state.strokes)..add(current),
        currentStroke: () => null,
        status: WorkspaceStatus.dirty,
      ),
    );
  }

  // ── Color ─────────────────────────────────────────────────────────────────

  /// Mengubah warna aktif untuk stroke berikutnya (TASK-008).
  ///
  /// Tidak memengaruhi stroke yang sudah ada (CON-CAN-001).
  void changeColor(Color color) {
    emit(state.copyWith(activeColor: color));
  }

  // ── Canvas lifecycle ──────────────────────────────────────────────────────

  /// Menghapus seluruh canvas dan mereset state ke empty (TASK-009).
  ///
  /// Guard: hanya dieksekusi saat status [WorkspaceStatus.dirty],
  /// [WorkspaceStatus.saveSuccess], atau [WorkspaceStatus.saveFailure].
  /// Tidak melakukan apa pun pada status lain.
  void clearCanvas() {
    final allowed =
        state.status == WorkspaceStatus.dirty ||
        state.status == WorkspaceStatus.saveSuccess ||
        state.status == WorkspaceStatus.saveFailure;
    if (!allowed) return;

    _clearCanvasUseCase.execute();
    emit(
      state.copyWith(
        strokes: const <StrokePath>[],
        currentStroke: () => null,
        status: WorkspaceStatus.empty,
        feedbackMessage: () => null,
      ),
    );
  }

  // ── Save dialog lifecycle ─────────────────────────────────────────────────

  /// Membuka dialog simpan; status → [WorkspaceStatus.saveDialogOpen] (TASK-010).
  ///
  /// Guard: hanya dieksekusi saat status [WorkspaceStatus.dirty].
  void openSaveDialog() {
    if (state.status != WorkspaceStatus.dirty) return;
    emit(state.copyWith(status: WorkspaceStatus.saveDialogOpen));
  }

  /// Menutup dialog simpan; status → [WorkspaceStatus.dirty] (TASK-011).
  ///
  /// Guard: hanya dieksekusi saat status [WorkspaceStatus.saveDialogOpen].
  void closeSaveDialog() {
    if (state.status != WorkspaceStatus.saveDialogOpen) return;
    emit(state.copyWith(status: WorkspaceStatus.dirty));
  }

  /// Memulai proses simpan; status → [WorkspaceStatus.saving] (TASK-012).
  ///
  /// Guard: hanya dieksekusi saat status [WorkspaceStatus.saveDialogOpen].
  void startSaving() {
    if (state.status != WorkspaceStatus.saveDialogOpen) return;
    emit(state.copyWith(status: WorkspaceStatus.saving));
  }

  // ── Save result ───────────────────────────────────────────────────────────

  /// Menandai simpan berhasil; status → [WorkspaceStatus.saveSuccess] (TASK-013).
  ///
  /// Canvas (strokes) tetap ada — tidak direset (REQ-CAN-012).
  /// [message] ditampilkan pada inline status region.
  void saveCompleted(String message) {
    emit(
      state.copyWith(
        status: WorkspaceStatus.saveSuccess,
        feedbackMessage: () => message,
      ),
    );
  }

  /// Menandai simpan gagal; status → [WorkspaceStatus.saveFailure] (TASK-014).
  ///
  /// Canvas (strokes) tetap ada — tidak direset (REQ-CAN-013).
  /// [message] ditampilkan pada inline status region.
  void saveFailed(String message) {
    emit(
      state.copyWith(
        status: WorkspaceStatus.saveFailure,
        feedbackMessage: () => message,
      ),
    );
  }

  /// Menutup feedback; status → [WorkspaceStatus.dirty] (TASK-015).
  ///
  /// Guard: hanya dieksekusi saat status [WorkspaceStatus.saveSuccess]
  /// atau [WorkspaceStatus.saveFailure].
  void dismissFeedback() {
    final isFeedbackActive =
        state.status == WorkspaceStatus.saveSuccess ||
        state.status == WorkspaceStatus.saveFailure;
    if (!isFeedbackActive) return;

    emit(
      state.copyWith(
        status: WorkspaceStatus.dirty,
        feedbackMessage: () => null,
      ),
    );
  }
}
