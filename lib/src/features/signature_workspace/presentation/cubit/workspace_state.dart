import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

import '../model/stroke_path.dart';

/// Status state machine [WorkspaceCubit] (§4.2 Workspace State Contract).
///
/// Urutan transisi normal:
/// [empty] → [dirty] → [saveDialogOpen] → [saving] → [saveSuccess]/[saveFailure]
enum WorkspaceStatus {
  /// Canvas kosong, belum ada stroke yang digambar.
  /// Tombol Simpan dan Hapus nonaktif pada status ini.
  empty,

  /// Canvas memiliki minimal satu stroke, siap simpan atau hapus.
  dirty,

  /// Dialog simpan sedang terbuka menunggu input nama file.
  saveDialogOpen,

  /// Proses simpan sedang berjalan secara asinkron.
  saving,

  /// Simpan berhasil; [WorkspaceState.feedbackMessage] berisi nama file.
  /// Canvas tetap ada (REQ-CAN-012).
  saveSuccess,

  /// Simpan gagal; [WorkspaceState.feedbackMessage] berisi pesan error.
  /// Canvas tetap ada (REQ-CAN-013).
  saveFailure,
}

/// State tunggal yang di-emit oleh [WorkspaceCubit].
///
/// Menggunakan [Equatable] agar [BlocBuilder] hanya rebuild saat nilai state
/// benar-benar berubah. Selalu immutable — setiap mutasi menghasilkan instance
/// baru via [copyWith].
///
/// NOTE-SPEC-001: Mengonsolidasikan `WorkspaceUiState` dan `WorkspaceCubitState`
/// menjadi satu class sesuai keputusan arsitektur di plan.
class WorkspaceState extends Equatable {
  const WorkspaceState({
    required this.strokes,
    this.currentStroke,
    required this.activeColor,
    required this.status,
    this.feedbackMessage,
  });

  /// Initial state: canvas kosong, warna aktif hitam, status [WorkspaceStatus.empty].
  const WorkspaceState.initial()
    : strokes = const <StrokePath>[],
      currentStroke = null,
      activeColor = const Color(0xFF000000),
      status = WorkspaceStatus.empty,
      feedbackMessage = null;

  /// Daftar stroke yang sudah selesai digambar, dalam urutan penggambaran.
  final List<StrokePath> strokes;

  /// Stroke yang sedang dalam proses digambar oleh pengguna.
  /// Null jika tidak ada gesture aktif.
  final StrokePath? currentStroke;

  /// Warna yang akan diterapkan pada stroke berikutnya.
  /// Perubahan warna tidak memengaruhi stroke yang sudah ada (CON-CAN-001).
  final Color activeColor;

  /// Status state machine workspace saat ini.
  final WorkspaceStatus status;

  /// Pesan feedback pasca-simpan yang ditampilkan di inline status region.
  /// Null jika tidak ada feedback aktif.
  final String? feedbackMessage;

  /// Membuat salinan state dengan field yang dipilih diganti.
  ///
  /// Untuk me-reset nullable field ke null, gunakan closure:
  /// ```dart
  /// state.copyWith(currentStroke: () => null)
  /// state.copyWith(feedbackMessage: () => null)
  /// ```
  WorkspaceState copyWith({
    List<StrokePath>? strokes,
    StrokePath? Function()? currentStroke,
    Color? activeColor,
    WorkspaceStatus? status,
    String? Function()? feedbackMessage,
  }) {
    return WorkspaceState(
      strokes: strokes ?? this.strokes,
      currentStroke: currentStroke != null
          ? currentStroke()
          : this.currentStroke,
      activeColor: activeColor ?? this.activeColor,
      status: status ?? this.status,
      feedbackMessage: feedbackMessage != null
          ? feedbackMessage()
          : this.feedbackMessage,
    );
  }

  @override
  List<Object?> get props => [
    strokes,
    currentStroke,
    activeColor,
    status,
    feedbackMessage,
  ];
}
