import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/media_storage_gateway.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/export_format.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/save_failure_reason.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_storage_gateway_impl.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_store_channel.dart';

// Mock class — mocktail mock konkret class via `implements`.
class _MockMediaStoreChannel extends Mock implements MediaStoreChannel {}

/// Helper: default SaveImage call untuk manajer argumen named-parameter matcher.
Future<StorageResult> _callSaveImage(
  MediaStorageGatewayImpl gateway, {
  String fileName = 'tandatangan',
  String extension = '.jpg',
  List<int> bytes = const [1, 2, 3],
  String mimeType = 'image/jpeg',
}) {
  return gateway.saveImage(
    fileName: fileName,
    extension: extension,
    bytes: bytes,
    mimeType: mimeType,
  );
}

void main() {
  late _MockMediaStoreChannel mockChannel;
  late MediaStorageGatewayImpl gateway;

  setUp(() {
    mockChannel = _MockMediaStoreChannel();
    gateway = MediaStorageGatewayImpl(channel: mockChannel);
  });

  // ─── fileExists ────────────────────────────────────────────────────────────

  group('fileExists', () {
    test('returns true ketika channel melaporkan file ada', () async {
      when(
        () => mockChannel.fileExistsInMediaStore('tandatangan.jpg'),
      ).thenAnswer((_) async => true);

      expect(await gateway.fileExists('tandatangan.jpg'), isTrue);
    });

    test('returns false ketika channel melaporkan file tidak ada', () async {
      when(
        () => mockChannel.fileExistsInMediaStore('tandatangan.jpg'),
      ).thenAnswer((_) async => false);

      expect(await gateway.fileExists('tandatangan.jpg'), isFalse);
    });

    test(
      'returns false (safe fallback) jika channel melempar PlatformException',
      () async {
        when(
          () => mockChannel.fileExistsInMediaStore('tandatangan.jpg'),
        ).thenThrow(PlatformException(code: 'UNKNOWN_FAILURE'));

        // Safe fallback: jangan abort save flow hanya karena gagal cek collision.
        expect(await gateway.fileExists('tandatangan.jpg'), isFalse);
      },
    );
  });

  // ─── saveImage sukses ──────────────────────────────────────────────────────

  group('saveImage — sukses', () {
    test(
      'API 33 — JPG: mengembalikan StorageResult dengan content URI',
      () async {
        when(
          () => mockChannel.saveToMediaStore(
            bytes: any(named: 'bytes'),
            fileName: any(named: 'fileName'),
            extension: any(named: 'extension'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenAnswer(
          (_) async => {
            'finalFileName': 'tandatangan.jpg',
            'resultUri': 'content://media/external/images/media/123',
          },
        );

        final result = await _callSaveImage(gateway);

        expect(result.finalFileName, 'tandatangan.jpg');
        expect(result.outputFormat, ExportFormat.jpg);
        expect(result.resultUri, 'content://media/external/images/media/123');
      },
    );

    test(
      'API 29 — PNG: outputFormat dipetakan dari mimeType image/png',
      () async {
        when(
          () => mockChannel.saveToMediaStore(
            bytes: any(named: 'bytes'),
            fileName: any(named: 'fileName'),
            extension: any(named: 'extension'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenAnswer(
          (_) async => {
            'finalFileName': 'tandatangan.png',
            'resultUri': 'content://media/external/images/media/456',
          },
        );

        final result = await _callSaveImage(
          gateway,
          extension: '.png',
          mimeType: 'image/png',
        );

        expect(result.outputFormat, ExportFormat.png);
        expect(result.finalFileName, 'tandatangan.png');
      },
    );

    test(
      'API 27 — file URI: mengembalikan StorageResult dengan file:// URI',
      () async {
        when(
          () => mockChannel.saveToMediaStore(
            bytes: any(named: 'bytes'),
            fileName: any(named: 'fileName'),
            extension: any(named: 'extension'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenAnswer(
          (_) async => {
            'finalFileName': 'tandatangan.jpg',
            'resultUri':
                'file:///storage/emulated/0/Pictures/TTD_Digital/tandatangan.jpg',
          },
        );

        final result = await _callSaveImage(gateway);

        expect(result.resultUri, startsWith('file://'));
      },
    );
  });

  // ─── saveImage — error mapping (TASK-010) ─────────────────────────────────

  group('saveImage — error mapping', () {
    void stubSaveThrows(PlatformException error) {
      when(
        () => mockChannel.saveToMediaStore(
          bytes: any(named: 'bytes'),
          fileName: any(named: 'fileName'),
          extension: any(named: 'extension'),
          mimeType: any(named: 'mimeType'),
        ),
      ).thenThrow(error);
    }

    test(
      'PERMISSION_DENIED → MediaStorageException(permissionDenied)',
      () async {
        stubSaveThrows(PlatformException(code: 'PERMISSION_DENIED'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.permissionDenied,
            ),
          ),
        );
      },
    );

    test(
      'MEDIA_INSERT_FAILED → MediaStorageException(mediaInsertFailed)',
      () async {
        stubSaveThrows(PlatformException(code: 'MEDIA_INSERT_FAILED'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.mediaInsertFailed,
            ),
          ),
        );
      },
    );

    test(
      'MEDIA_WRITE_FAILED → MediaStorageException(mediaWriteFailed)',
      () async {
        stubSaveThrows(PlatformException(code: 'MEDIA_WRITE_FAILED'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.mediaWriteFailed,
            ),
          ),
        );
      },
    );

    test(
      'STORAGE_UNAVAILABLE → MediaStorageException(storageUnavailable)',
      () async {
        stubSaveThrows(PlatformException(code: 'STORAGE_UNAVAILABLE'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.storageUnavailable,
            ),
          ),
        );
      },
    );

    test(
      'unknown error code → MediaStorageException(unknownFailure)',
      () async {
        stubSaveThrows(PlatformException(code: 'SOME_UNEXPECTED_CODE'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.unknownFailure,
            ),
          ),
        );
      },
    );
  });

  // ─── Phase 3 — Legacy API 21-28 explicit scenarios ────────────────────────
  //
  // Kotlin side (MediaStoreChannel.saveViaFileSystem / fileExistsViaFileSystem)
  // menangani API 21-28 secara internal. Test di sini memverifikasi bahwa
  // Dart gateway meneruskan hasil dari Kotlin dengan benar (TASK-011-013).

  group('Phase 3 — Legacy API 21-28', () {
    // Helper stub untuk legacy save response.
    void stubLegacySave({
      String fileName = 'tandatangan',
      String extension = '.jpg',
    }) {
      when(
        () => mockChannel.saveToMediaStore(
          bytes: any(named: 'bytes'),
          fileName: any(named: 'fileName'),
          extension: any(named: 'extension'),
          mimeType: any(named: 'mimeType'),
        ),
      ).thenAnswer(
        (_) async => {
          'finalFileName': '$fileName$extension',
          'resultUri':
              'file:///storage/emulated/0/Pictures/TTD_Digital/$fileName$extension',
        },
      );
    }

    test(
      'TASK-011: finalFileName terbentuk dengan benar dari fileName + extension',
      () async {
        stubLegacySave(fileName: 'tandatangan', extension: '.jpg');

        final result = await _callSaveImage(gateway);

        expect(result.finalFileName, 'tandatangan.jpg');
      },
    );

    test(
      'TASK-011: resultUri mengandung folder TTD_Digital (REQ-INF-002)',
      () async {
        stubLegacySave(fileName: 'paraf', extension: '.png');

        final result = await _callSaveImage(
          gateway,
          fileName: 'paraf',
          extension: '.png',
          mimeType: 'image/png',
        );

        expect(result.resultUri, contains('TTD_Digital'));
        expect(result.resultUri, contains('paraf.png'));
      },
    );

    test(
      'TASK-012: fileExists returns true untuk file yang ada di path legacy',
      () async {
        when(
          () => mockChannel.fileExistsInMediaStore('tandatangan.jpg'),
        ).thenAnswer((_) async => true);

        expect(await gateway.fileExists('tandatangan.jpg'), isTrue);
      },
    );

    test(
      'TASK-012: fileExists returns false untuk file yang tidak ada di path legacy',
      () async {
        when(
          () => mockChannel.fileExistsInMediaStore('tidak_ada.jpg'),
        ).thenAnswer((_) async => false);

        expect(await gateway.fileExists('tidak_ada.jpg'), isFalse);
      },
    );

    test(
      'TASK-013: IO exception saat write → MediaStorageException(mediaWriteFailed)',
      () async {
        when(
          () => mockChannel.saveToMediaStore(
            bytes: any(named: 'bytes'),
            fileName: any(named: 'fileName'),
            extension: any(named: 'extension'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenThrow(PlatformException(code: 'MEDIA_WRITE_FAILED'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.mediaWriteFailed,
            ),
          ),
        );
      },
    );

    test(
      'TASK-013: directory creation failure → MediaStorageException(storageUnavailable)',
      () async {
        when(
          () => mockChannel.saveToMediaStore(
            bytes: any(named: 'bytes'),
            fileName: any(named: 'fileName'),
            extension: any(named: 'extension'),
            mimeType: any(named: 'mimeType'),
          ),
        ).thenThrow(PlatformException(code: 'STORAGE_UNAVAILABLE'));

        await expectLater(
          () => _callSaveImage(gateway),
          throwsA(
            isA<MediaStorageException>().having(
              (e) => e.reason,
              'reason',
              SaveFailureReason.storageUnavailable,
            ),
          ),
        );
      },
    );
  });
}
