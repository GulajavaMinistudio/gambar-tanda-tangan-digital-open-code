import '../../../core/result/result_types.dart';

import 'file_name.dart';

/// Failure reason ketika nama file kosong setelah trim dan sanitasi.
class EmptyFileNameFailure extends FailureReason {
  const EmptyFileNameFailure();
}

/// Memvalidasi raw string input menjadi [FileName] yang valid.
///
/// Memisahkan validasi dari construction — mengembalikan [Result]
/// daripada melempar exception, sesuai clean code guideline (GUD-001).
///
/// Contoh penggunaan:
/// ```dart
/// final result = const FileNameValidator().validate(rawInput);
/// switch (result) {
///   case Success(:final data) => // gunakan data.value
///   case Failure(:final reason) => // tampilkan pesan error
/// }
/// ```
class FileNameValidator {
  const FileNameValidator();

  /// Mengembalikan [Success] berisi [FileName] jika [rawInput] valid,
  /// atau [Failure] berisi [EmptyFileNameFailure] jika kosong setelah sanitasi.
  Result<FileName> validate(String rawInput) {
    try {
      return Success(data: FileName(rawInput));
    } on InvalidFileNameException {
      return const Failure(reason: EmptyFileNameFailure());
    }
  }
}
