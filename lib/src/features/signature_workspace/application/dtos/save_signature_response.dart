import 'package:equatable/equatable.dart';

import '../../domain/export_format.dart';

/// DTO dari application ke presentation untuk hasil simpan tanda tangan.
class SaveSignatureResponse extends Equatable {
  const SaveSignatureResponse({
    required this.finalFileName,
    required this.outputFormat,
    required this.resultUri,
  });

  /// Nama file final yang benar-benar tersimpan.
  final String finalFileName;

  /// Format output gambar yang tersimpan.
  final ExportFormat outputFormat;

  /// URI hasil file yang tersimpan di storage perangkat.
  final String resultUri;

  @override
  List<Object?> get props => [finalFileName, outputFormat, resultUri];
}
