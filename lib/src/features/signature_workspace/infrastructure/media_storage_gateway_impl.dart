import 'package:flutter/services.dart';

import '../application/gateways/media_storage_gateway.dart';
import '../domain/export_format.dart';
import '../domain/save_failure_reason.dart';
import 'media_store_channel.dart';

/// Exception internal yang membawa [SaveFailureReason] dari infrastructure layer.
///
/// Dilempar oleh [MediaStorageGatewayImpl] saat operasi storage gagal.
/// Use case menangkap exception ini (sebagai generic `Exception`) dan
/// memetakannya ke [SaveFailureReason] yang sesuai (CON-INF-003).
final class MediaStorageException implements Exception {
  const MediaStorageException(this.reason);

  final SaveFailureReason reason;

  @override
  String toString() => 'MediaStorageException(${reason.name})';
}

/// Implementasi konkret [MediaStorageGateway] menggunakan custom
/// `ttd_digital/media_store` MethodChannel.
///
/// Mendelegasikan SEMUA operasi storage ke [MediaStoreChannel].
/// Kotlin side menangani branching API level Android (29+ vs 21-28) secara
/// internal — Flutter layer sepenuhnya agnostik terhadap API level (REQ-INF-009).
///
/// Error mapping (TASK-010):
/// - `PERMISSION_DENIED` → [SaveFailureReason.permissionDenied]
/// - `MEDIA_INSERT_FAILED` → [SaveFailureReason.mediaInsertFailed]
/// - `MEDIA_WRITE_FAILED` → [SaveFailureReason.mediaWriteFailed]
/// - `STORAGE_UNAVAILABLE` → [SaveFailureReason.storageUnavailable]
/// - lainnya → [SaveFailureReason.unknownFailure]
class MediaStorageGatewayImpl implements MediaStorageGateway {
  const MediaStorageGatewayImpl({required MediaStoreChannel channel})
    : _channel = channel;

  final MediaStoreChannel _channel;

  /// Mengecek apakah file dengan [fullName] sudah ada di storage.
  ///
  /// Kotlin side menggunakan MediaStore query (API 29+) atau file system check
  /// (API 21-28) secara transparan.
  ///
  /// Returns `false` jika terjadi [PlatformException] — lebih aman daripada
  /// menghentikan save flow karena kemungkinan collision tidak terdeteksi.
  @override
  Future<bool> fileExists(String fullName) async {
    try {
      return await _channel.fileExistsInMediaStore(fullName);
    } on PlatformException {
      return false;
    }
  }

  /// Menyimpan [bytes] gambar ke Android storage.
  ///
  /// Kotlin side memilih antara:
  /// - API 29+: MediaStore dengan `IS_PENDING` atomic write (GUD-INF-001).
  /// - API 21-28: File system langsung + MediaScannerConnection (REQ-INF-004).
  ///
  /// Returns [StorageResult] berisi `finalFileName`, `outputFormat`, `resultUri`.
  /// Throws [MediaStorageException] dengan [SaveFailureReason] yang sesuai
  /// jika operasi gagal (CON-INF-003).
  @override
  Future<StorageResult> saveImage({
    required String fileName,
    required String extension,
    required List<int> bytes,
    required String mimeType,
  }) async {
    try {
      final result = await _channel.saveToMediaStore(
        bytes: bytes,
        fileName: fileName,
        extension: extension,
        mimeType: mimeType,
      );

      return StorageResult(
        finalFileName: result['finalFileName'] ?? '$fileName$extension',
        outputFormat: _formatFromMimeType(mimeType),
        resultUri: result['resultUri'] ?? '',
      );
    } on PlatformException catch (e) {
      throw _mapPlatformException(e);
    } catch (_) {
      throw const MediaStorageException(SaveFailureReason.unknownFailure);
    }
  }

  ExportFormat _formatFromMimeType(String mimeType) {
    return switch (mimeType) {
      'image/png' => ExportFormat.png,
      _ => ExportFormat.jpg,
    };
  }

  // TASK-010 — Memetakan PlatformException.code dari Kotlin ke SaveFailureReason.
  MediaStorageException _mapPlatformException(PlatformException e) {
    return switch (e.code) {
      'PERMISSION_DENIED' => const MediaStorageException(
        SaveFailureReason.permissionDenied,
      ),
      'MEDIA_INSERT_FAILED' => const MediaStorageException(
        SaveFailureReason.mediaInsertFailed,
      ),
      'MEDIA_WRITE_FAILED' => const MediaStorageException(
        SaveFailureReason.mediaWriteFailed,
      ),
      'STORAGE_UNAVAILABLE' => const MediaStorageException(
        SaveFailureReason.storageUnavailable,
      ),
      _ => const MediaStorageException(SaveFailureReason.unknownFailure),
    };
  }
}
