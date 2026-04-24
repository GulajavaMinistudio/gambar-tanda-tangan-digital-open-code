import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/save_failure_reason.dart';

void main() {
  group('SaveFailureReason', () {
    test('memiliki tepat 9 values', () {
      expect(SaveFailureReason.values.length, equals(9));
    });

    test('seluruh values sesuai taxonomy yang didefinisikan', () {
      expect(
        SaveFailureReason.values,
        equals(const [
          SaveFailureReason.emptyFileName,
          SaveFailureReason.emptyCanvas,
          SaveFailureReason.permissionDenied,
          SaveFailureReason.permissionPermanentlyDenied,
          SaveFailureReason.storageUnavailable,
          SaveFailureReason.mediaInsertFailed,
          SaveFailureReason.mediaWriteFailed,
          SaveFailureReason.mediaIndexingTimeout,
          SaveFailureReason.unknownFailure,
        ]),
      );
    });

    test('equality enum bekerja benar', () {
      expect(
        SaveFailureReason.permissionDenied,
        equals(SaveFailureReason.permissionDenied),
      );
      expect(
        SaveFailureReason.permissionDenied,
        isNot(equals(SaveFailureReason.permissionPermanentlyDenied)),
      );
    });
  });
}
