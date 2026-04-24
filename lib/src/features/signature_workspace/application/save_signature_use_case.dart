import '../../../core/result/result_types.dart';

import '../domain/domain.dart';
import 'dtos/dtos.dart';
import 'gateways/gateways.dart';

/// Use case utama untuk orkestrasi proses simpan tanda tangan.
class SaveSignatureUseCase {
  SaveSignatureUseCase({
    required PermissionGateway permissionGateway,
    required MediaStorageGateway mediaStorageGateway,
    required TimeProvider timeProvider,
    required ImageExporter imageExporter,
    required FileNameValidator fileNameValidator,
    required CollisionResolver collisionResolver,
  }) : _permissionGateway = permissionGateway,
       _mediaStorageGateway = mediaStorageGateway,
       _timeProvider = timeProvider,
       _imageExporter = imageExporter,
       _fileNameValidator = fileNameValidator,
       _collisionResolver = collisionResolver;

  final PermissionGateway _permissionGateway;
  final MediaStorageGateway _mediaStorageGateway;
  final TimeProvider _timeProvider;
  final ImageExporter _imageExporter;
  final FileNameValidator _fileNameValidator;
  final CollisionResolver _collisionResolver;

  Future<Result<SaveSignatureResponse>> execute(
    SaveSignatureRequest request,
  ) async {
    final validatedFileName = _fileNameValidator.validate(request.rawFileName);

    switch (validatedFileName) {
      case Failure():
        return const Failure<SaveSignatureResponse>(
          reason: SaveFailureReason.emptyFileName,
        );
      case Success(:final data):
        final fileName = data;
        final permissionResult = await _ensureSavePermission();
        switch (permissionResult) {
          case Failure(:final reason):
            return Failure<SaveSignatureResponse>(reason: reason);
          case Success():
        }

        final exportResult = await _exportCanvas(request.exportFormat);
        switch (exportResult) {
          case Failure(:final reason):
            return Failure<SaveSignatureResponse>(reason: reason);
          case Success(:final data):
            final exportedBytes = data;
            return _saveSignature(
              baseFileName: fileName.value,
              exportFormat: request.exportFormat,
              bytes: exportedBytes,
            );
        }
    }
  }

  Future<Result<PermissionStatus>> _ensureSavePermission() async {
    try {
      final currentStatus = await _permissionGateway.checkSavePermission();
      if (currentStatus == PermissionStatus.granted) {
        return const Success(data: PermissionStatus.granted);
      }

      final requestedStatus = await _permissionGateway.requestSavePermission();
      return switch (requestedStatus) {
        PermissionStatus.granted => const Success(
          data: PermissionStatus.granted,
        ),
        PermissionStatus.denied => const Failure(
          reason: SaveFailureReason.permissionDenied,
        ),
        PermissionStatus.permanentlyDenied => const Failure(
          reason: SaveFailureReason.permissionPermanentlyDenied,
        ),
      };
    } catch (_) {
      return const Failure(reason: SaveFailureReason.unknownFailure);
    }
  }

  Future<Result<List<int>>> _exportCanvas(ExportFormat format) async {
    try {
      final bytes = await _imageExporter.exportCanvas(format: format);
      return Success(data: bytes);
    } catch (_) {
      return const Failure(reason: SaveFailureReason.unknownFailure);
    }
  }

  Future<Result<SaveSignatureResponse>> _saveSignature({
    required String baseFileName,
    required ExportFormat exportFormat,
    required List<int> bytes,
  }) async {
    try {
      final resolvedBaseFileName = await _resolveBaseFileName(
        baseFileName: baseFileName,
        exportFormat: exportFormat,
      );

      final storageResult = await _mediaStorageGateway.saveImage(
        fileName: resolvedBaseFileName,
        extension: exportFormat.extension,
        bytes: bytes,
        mimeType: exportFormat.mimeType,
      );

      return Success(
        data: SaveSignatureResponse(
          finalFileName: storageResult.finalFileName,
          outputFormat: storageResult.outputFormat,
          resultUri: storageResult.resultUri,
        ),
      );
    } catch (_) {
      return const Failure(reason: SaveFailureReason.mediaWriteFailed);
    }
  }

  Future<String> _resolveBaseFileName({
    required String baseFileName,
    required ExportFormat exportFormat,
  }) async {
    final logicalFullName = _buildLogicalFullName(baseFileName, exportFormat);
    final hasCollision = await _mediaStorageGateway.fileExists(logicalFullName);
    if (!hasCollision) {
      return baseFileName;
    }

    return _collisionResolver.resolve(baseFileName, _timeProvider.now());
  }

  String _buildLogicalFullName(String baseFileName, ExportFormat exportFormat) {
    return '$baseFileName${exportFormat.extension}';
  }
}
