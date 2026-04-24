import '../../../core/result/result_types.dart';

/// Use case untuk menghapus seluruh isi canvas.
///
/// Sangat sederhana — hanya mengembalikan [Success] yang menandakan
/// presentation layer boleh mereset canvas ke empty state
/// (ASSUMPTION-003). Logika reset visual ada di widget/Cubit,
/// bukan di domain.
class ClearCanvasUseCase {
  const ClearCanvasUseCase();

  /// Selalu mengembalikan [Success] tanpa data.
  Result<void> execute() {
    return const Success<void>(data: null);
  }
}
