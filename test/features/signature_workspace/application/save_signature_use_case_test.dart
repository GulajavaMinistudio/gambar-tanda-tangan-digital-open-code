import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/core/result/result_types.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/dtos/dtos.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/save_signature_use_case.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/domain.dart';

class _MockPermissionGateway extends Mock implements PermissionGateway {}

class _MockMediaStorageGateway extends Mock implements MediaStorageGateway {}

class _MockTimeProvider extends Mock implements TimeProvider {}

class _MockImageExporter extends Mock implements ImageExporter {}

void main() {
  late _MockPermissionGateway permissionGateway;
  late _MockMediaStorageGateway mediaStorageGateway;
  late _MockTimeProvider timeProvider;
  late _MockImageExporter imageExporter;
  late SaveSignatureUseCase useCase;

  setUp(() {
    permissionGateway = _MockPermissionGateway();
    mediaStorageGateway = _MockMediaStorageGateway();
    timeProvider = _MockTimeProvider();
    imageExporter = _MockImageExporter();

    useCase = SaveSignatureUseCase(
      permissionGateway: permissionGateway,
      mediaStorageGateway: mediaStorageGateway,
      timeProvider: timeProvider,
      imageExporter: imageExporter,
      fileNameValidator: const FileNameValidator(),
      collisionResolver: const CollisionResolver(),
    );
  });

  group('SaveSignatureUseCase.execute', () {
    test('nama file kosong mengembalikan Failure(emptyFileName)', () async {
      const request = SaveSignatureRequest(
        rawFileName: '   ',
        exportFormat: ExportFormat.png,
      );

      final result = await useCase.execute(request);

      expect(
        result,
        const Failure<SaveSignatureResponse>(
          reason: SaveFailureReason.emptyFileName,
        ),
      );
      verifyZeroInteractions(permissionGateway);
      verifyZeroInteractions(mediaStorageGateway);
      verifyZeroInteractions(timeProvider);
      verifyZeroInteractions(imageExporter);
    });

    test('permission denied mengembalikan Failure(permissionDenied)', () async {
      const request = SaveSignatureRequest(
        rawFileName: 'dokumen',
        exportFormat: ExportFormat.png,
      );

      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.denied);
      when(
        () => permissionGateway.requestSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.denied);

      final result = await useCase.execute(request);

      expect(
        result,
        const Failure<SaveSignatureResponse>(
          reason: SaveFailureReason.permissionDenied,
        ),
      );
      verifyInOrder([
        () => permissionGateway.checkSavePermission(),
        () => permissionGateway.requestSavePermission(),
      ]);
      verifyNoMoreInteractions(permissionGateway);
      verifyZeroInteractions(mediaStorageGateway);
      verifyZeroInteractions(timeProvider);
      verifyZeroInteractions(imageExporter);
    });

    test(
      'permission permanently denied mengembalikan Failure(permissionPermanentlyDenied)',
      () async {
        const request = SaveSignatureRequest(
          rawFileName: 'dokumen',
          exportFormat: ExportFormat.png,
        );

        when(
          () => permissionGateway.checkSavePermission(),
        ).thenAnswer((_) async => PermissionStatus.denied);
        when(
          () => permissionGateway.requestSavePermission(),
        ).thenAnswer((_) async => PermissionStatus.permanentlyDenied);

        final result = await useCase.execute(request);

        expect(
          result,
          const Failure<SaveSignatureResponse>(
            reason: SaveFailureReason.permissionPermanentlyDenied,
          ),
        );
        verifyInOrder([
          () => permissionGateway.checkSavePermission(),
          () => permissionGateway.requestSavePermission(),
        ]);
        verifyNoMoreInteractions(permissionGateway);
        verifyZeroInteractions(mediaStorageGateway);
        verifyZeroInteractions(timeProvider);
        verifyZeroInteractions(imageExporter);
      },
    );

    test(
      'save sukses tanpa collision mengembalikan Success(response)',
      () async {
        const request = SaveSignatureRequest(
          rawFileName: 'dokumen_ttd',
          exportFormat: ExportFormat.png,
        );
        final exportedBytes = <int>[1, 2, 3, 4];
        const storageResult = StorageResult(
          finalFileName: 'dokumen_ttd.png',
          outputFormat: ExportFormat.png,
          resultUri: 'content://media/external/images/media/42',
        );

        when(
          () => permissionGateway.checkSavePermission(),
        ).thenAnswer((_) async => PermissionStatus.granted);
        when(
          () => imageExporter.exportCanvas(format: ExportFormat.png),
        ).thenAnswer((_) async => exportedBytes);
        when(
          () => mediaStorageGateway.fileExists('dokumen_ttd.png'),
        ).thenAnswer((_) async => false);
        when(
          () => mediaStorageGateway.saveImage(
            fileName: 'dokumen_ttd',
            extension: '.png',
            bytes: exportedBytes,
            mimeType: 'image/png',
          ),
        ).thenAnswer((_) async => storageResult);

        final result = await useCase.execute(request);

        expect(
          result,
          const Success<SaveSignatureResponse>(
            data: SaveSignatureResponse(
              finalFileName: 'dokumen_ttd.png',
              outputFormat: ExportFormat.png,
              resultUri: 'content://media/external/images/media/42',
            ),
          ),
        );
        verifyInOrder([
          () => permissionGateway.checkSavePermission(),
          () => imageExporter.exportCanvas(format: ExportFormat.png),
          () => mediaStorageGateway.fileExists('dokumen_ttd.png'),
          () => mediaStorageGateway.saveImage(
            fileName: 'dokumen_ttd',
            extension: '.png',
            bytes: exportedBytes,
            mimeType: 'image/png',
          ),
        ]);
        verifyNoMoreInteractions(permissionGateway);
        verifyNoMoreInteractions(mediaStorageGateway);
        verifyZeroInteractions(timeProvider);
        verifyNoMoreInteractions(imageExporter);
      },
    );

    test('save sukses dengan collision menambahkan suffix timestamp', () async {
      const request = SaveSignatureRequest(
        rawFileName: 'dokumen_ttd',
        exportFormat: ExportFormat.jpg,
      );
      final exportedBytes = <int>[9, 8, 7];
      final now = DateTime(2026, 3, 30, 14, 5, 9);
      const resolvedBaseFileName = 'dokumen_ttd_20260330_140509';
      const storageResult = StorageResult(
        finalFileName: 'dokumen_ttd_20260330_140509.jpg',
        outputFormat: ExportFormat.jpg,
        resultUri: 'content://media/external/images/media/88',
      );

      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);
      when(
        () => imageExporter.exportCanvas(format: ExportFormat.jpg),
      ).thenAnswer((_) async => exportedBytes);
      when(
        () => mediaStorageGateway.fileExists('dokumen_ttd.jpg'),
      ).thenAnswer((_) async => true);
      when(() => timeProvider.now()).thenReturn(now);
      when(
        () => mediaStorageGateway.saveImage(
          fileName: resolvedBaseFileName,
          extension: '.jpg',
          bytes: exportedBytes,
          mimeType: 'image/jpeg',
        ),
      ).thenAnswer((_) async => storageResult);

      final result = await useCase.execute(request);

      expect(
        result,
        const Success<SaveSignatureResponse>(
          data: SaveSignatureResponse(
            finalFileName: 'dokumen_ttd_20260330_140509.jpg',
            outputFormat: ExportFormat.jpg,
            resultUri: 'content://media/external/images/media/88',
          ),
        ),
      );
      verifyInOrder([
        () => permissionGateway.checkSavePermission(),
        () => imageExporter.exportCanvas(format: ExportFormat.jpg),
        () => mediaStorageGateway.fileExists('dokumen_ttd.jpg'),
        () => timeProvider.now(),
        () => mediaStorageGateway.saveImage(
          fileName: resolvedBaseFileName,
          extension: '.jpg',
          bytes: exportedBytes,
          mimeType: 'image/jpeg',
        ),
      ]);
      verifyNoMoreInteractions(permissionGateway);
      verifyNoMoreInteractions(mediaStorageGateway);
      verifyNoMoreInteractions(timeProvider);
      verifyNoMoreInteractions(imageExporter);
    });

    test('storage gagal mengembalikan Failure(mediaWriteFailed)', () async {
      const request = SaveSignatureRequest(
        rawFileName: 'dokumen_ttd',
        exportFormat: ExportFormat.png,
      );
      final exportedBytes = <int>[5, 4, 3];

      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);
      when(
        () => imageExporter.exportCanvas(format: ExportFormat.png),
      ).thenAnswer((_) async => exportedBytes);
      when(
        () => mediaStorageGateway.fileExists('dokumen_ttd.png'),
      ).thenAnswer((_) async => false);
      when(
        () => mediaStorageGateway.saveImage(
          fileName: 'dokumen_ttd',
          extension: '.png',
          bytes: exportedBytes,
          mimeType: 'image/png',
        ),
      ).thenThrow(Exception('write failed'));

      final result = await useCase.execute(request);

      expect(
        result,
        const Failure<SaveSignatureResponse>(
          reason: SaveFailureReason.mediaWriteFailed,
        ),
      );
      verifyInOrder([
        () => permissionGateway.checkSavePermission(),
        () => imageExporter.exportCanvas(format: ExportFormat.png),
        () => mediaStorageGateway.fileExists('dokumen_ttd.png'),
        () => mediaStorageGateway.saveImage(
          fileName: 'dokumen_ttd',
          extension: '.png',
          bytes: exportedBytes,
          mimeType: 'image/png',
        ),
      ]);
      verifyNoMoreInteractions(permissionGateway);
      verifyNoMoreInteractions(mediaStorageGateway);
      verifyZeroInteractions(timeProvider);
      verifyNoMoreInteractions(imageExporter);
    });

    test('export gagal mengembalikan Failure(unknownFailure)', () async {
      const request = SaveSignatureRequest(
        rawFileName: 'dokumen_ttd',
        exportFormat: ExportFormat.png,
      );

      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);
      when(
        () => imageExporter.exportCanvas(format: ExportFormat.png),
      ).thenThrow(Exception('export failed'));

      final result = await useCase.execute(request);

      expect(
        result,
        const Failure<SaveSignatureResponse>(
          reason: SaveFailureReason.unknownFailure,
        ),
      );
      verifyInOrder([
        () => permissionGateway.checkSavePermission(),
        () => imageExporter.exportCanvas(format: ExportFormat.png),
      ]);
      verifyNoMoreInteractions(permissionGateway);
      verifyZeroInteractions(mediaStorageGateway);
      verifyZeroInteractions(timeProvider);
      verifyNoMoreInteractions(imageExporter);
    });
  });
}
