import 'package:equatable/equatable.dart';

/// Exception dilempar ketika nama file kosong setelah trim dan sanitasi.
///
/// Gunakan [FileNameValidator] untuk mendapatkan [Result] secara aman
/// daripada menangkap exception ini secara langsung.
class InvalidFileNameException implements Exception {
  const InvalidFileNameException();
}

/// Value object untuk nama file yang sudah tersanitasi (REQ-CAN-008 — REQ-CAN-010).
///
/// Constructor melakukan secara berurutan:
/// 1. Trim whitespace dari awal dan akhir input.
/// 2. Mengganti 9 karakter terlarang `\ / : * ? " < > |` dengan `_`
///    untuk mencegah path traversal attack (SEC-001).
/// 3. Melempar [InvalidFileNameException] jika hasil kosong setelah
///    normalisasi (yaitu input kosong atau hanya whitespace).
///
/// Karakter terlarang yang ada diganti `_`, bukan dihapus — sehingga
/// hanya input kosong / whitespace-only yang ditolak.
class FileName extends Equatable {
  FileName(String raw) : value = _sanitize(raw);

  final String value;

  // 9 karakter terlarang pada nama file Windows/POSIX (SEC-001).
  static final RegExp _forbidden = RegExp(r'[\\/:*?"<>|]');

  static String _sanitize(String raw) {
    final trimmed = raw.trim();
    final sanitized = trimmed.replaceAll(_forbidden, '_');
    if (sanitized.isEmpty) throw const InvalidFileNameException();
    return sanitized;
  }

  @override
  List<Object?> get props => [value];
}
