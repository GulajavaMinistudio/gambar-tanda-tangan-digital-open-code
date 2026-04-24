import '../../../core/result/failure_reason.dart';

/// Taxonomy kegagalan proses simpan signature (spec infrastructure §4.4).
enum SaveFailureReason implements FailureReason {
  emptyFileName,
  emptyCanvas,
  permissionDenied,
  permissionPermanentlyDenied,
  storageUnavailable,
  mediaInsertFailed,
  mediaWriteFailed,
  mediaIndexingTimeout,
  unknownFailure,
}
