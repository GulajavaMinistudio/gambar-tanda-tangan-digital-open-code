import 'package:equatable/equatable.dart';

import '../../domain/export_format.dart';

/// DTO dari presentation ke application untuk permintaan simpan tanda tangan.
class SaveSignatureRequest extends Equatable {
  const SaveSignatureRequest({
    required this.rawFileName,
    required this.exportFormat,
  });

  /// Nama file mentah dari input user sebelum divalidasi/sanitasi.
  final String rawFileName;

  /// Format file hasil export yang diinginkan.
  final ExportFormat exportFormat;

  @override
  List<Object?> get props => [rawFileName, exportFormat];
}
