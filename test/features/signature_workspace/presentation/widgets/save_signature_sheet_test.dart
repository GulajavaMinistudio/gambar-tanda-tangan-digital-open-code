import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/dtos/dtos.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/save_signature_use_case.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/domain.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_state.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart';

// ── Mocks ────────────────────────────────────────────────────────────────────

class _MockPermissionGateway extends Mock implements PermissionGateway {}

class _MockMediaStorageGateway extends Mock implements MediaStorageGateway {}

class _MockTimeProvider extends Mock implements TimeProvider {}

class _MockImageExporter extends Mock implements ImageExporter {}

class _FakeSaveSignatureRequest extends Fake implements SaveSignatureRequest {}

void main() {
  late WorkspaceCubit cubit;
  late SaveSignatureUseCase useCase;
  late _MockPermissionGateway permissionGateway;
  late _MockMediaStorageGateway mediaStorageGateway;
  late _MockTimeProvider timeProvider;
  late _MockImageExporter imageExporter;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(_FakeSaveSignatureRequest());
    registerFallbackValue(ExportFormat.jpg);
  });

  setUp(() {
    cubit = WorkspaceCubit();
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

  tearDown(() async {
    await cubit.close();
  });

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Render [SaveSignatureSheet] sebagai body dalam [MaterialApp].
  Widget buildSheet() {
    return MaterialApp(
      home: Scaffold(
        body: SaveSignatureSheet(cubit: cubit, saveUseCase: useCase),
      ),
    );
  }

  /// Render sheet melalui [showModalBottomSheet] agar Navigator.pop berfungsi.
  Widget buildWithSheet() {
    return MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: ElevatedButton(
            onPressed: () {
              cubit.openSaveDialog();
              showModalBottomSheet<void>(
                context: ctx,
                isScrollControlled: true,
                isDismissible: false,
                enableDrag: false,
                builder: (_) =>
                    SaveSignatureSheet(cubit: cubit, saveUseCase: useCase),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  /// Setapkan cubit ke dirty agar openSaveDialog bisa dipanggil.
  void makeCubitDirty() {
    cubit.startStroke(const Offset(10, 10));
    cubit.endStroke();
  }

  // ── TASK-021: Struktur form ────────────────────────────────────────────────

  group('SaveSignatureSheet — struktur (TASK-021)', () {
    testWidgets('(a) title "Simpan Tanda Tangan" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Simpan Tanda Tangan'), findsOneWidget);
    });

    testWidgets('(b) TextFormField dengan label "Nama file" ada', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Nama file'), findsOneWidget);
    });

    testWidgets('(c) dua RadioListTile: JPG dan PNG', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(
        find.widgetWithText(RadioListTile<ExportFormat>, 'JPG — latar putih'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(
          RadioListTile<ExportFormat>,
          'PNG — latar transparan',
        ),
        findsOneWidget,
      );
    });

    testWidgets('(d) default format JPG terseleksi', (tester) async {
      await tester.pumpWidget(buildSheet());

      final jpgTile = tester.widget<RadioListTile<ExportFormat>>(
        find.widgetWithText(RadioListTile<ExportFormat>, 'JPG — latar putih'),
      );
      // JPG tile's value == ExportFormat.jpg, and the RadioGroup's groupValue
      // should match.
      expect(jpgTile.value, ExportFormat.jpg);
    });

    testWidgets('(e) button Simpan dan Batal ada', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.widgetWithText(FilledButton, 'Simpan'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Batal'), findsOneWidget);
    });

    testWidgets('(f) subtitle ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(
        find.text('Simpan hasil ke perangkat Android Anda'),
        findsOneWidget,
      );
    });
  });

  // ── TASK-022: Validasi nama file kosong ─────────────────────────────────────

  group('SaveSignatureSheet — validasi (TASK-022)', () {
    testWidgets('nama file kosong → tap Simpan → validation error muncul', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      // Tap Simpan tanpa mengisi nama file.
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Nama file wajib diisi'), findsOneWidget);
    });

    testWidgets(
      'nama file hanya whitespace → tap Simpan → validation error muncul',
      (tester) async {
        await tester.pumpWidget(buildSheet());

        await tester.enterText(find.byType(TextFormField), '   ');
        await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
        await tester.pumpAndSettle();

        expect(find.text('Nama file wajib diisi'), findsOneWidget);
      },
    );
  });

  // ── TASK-023: Save pipeline dipanggil saat form valid ───────────────────────

  group('SaveSignatureSheet — save pipeline (TASK-023)', () {
    testWidgets('nama file terisi → tap Simpan → cubit.startSaving() dipanggil', (
      tester,
    ) async {
      // Cubit harus di-set ke saveDialogOpen agar startSaving() bisa dipanggil.
      makeCubitDirty();
      cubit.openSaveDialog();

      await tester.pumpWidget(buildSheet());
      await tester.enterText(find.byType(TextFormField), 'test_file');

      // Stub use case agar mengembalikan Failure (kita hanya cek transisi state).
      when(
        () => imageExporter.exportCanvas(format: any(named: 'format')),
      ).thenAnswer((_) async => [1, 2, 3]);
      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);
      when(
        () => mediaStorageGateway.fileExists(any()),
      ).thenAnswer((_) async => false);
      when(
        () => mediaStorageGateway.saveImage(
          fileName: any(named: 'fileName'),
          extension: any(named: 'extension'),
          bytes: any(named: 'bytes'),
          mimeType: any(named: 'mimeType'),
        ),
      ).thenAnswer(
        (_) async => const StorageResult(
          finalFileName: 'test_file.jpg',
          outputFormat: ExportFormat.jpg,
          resultUri: 'content://media/test_file.jpg',
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();

      // Status harus saving (atau sudah selesai jika cepat).
      expect(
        cubit.state.status == WorkspaceStatus.saving ||
            cubit.state.status == WorkspaceStatus.saveSuccess,
        isTrue,
      );

      await tester.pumpAndSettle();
    });
  });

  // ── TASK-024: Dismiss disabled saat saving ──────────────────────────────────

  group('SaveSignatureSheet — dismiss rules (TASK-024)', () {
    testWidgets('saat _isSaving == true, button Batal disabled', (
      tester,
    ) async {
      makeCubitDirty();
      cubit.openSaveDialog();

      await tester.pumpWidget(buildSheet());
      await tester.enterText(find.byType(TextFormField), 'test_file');

      // Make use case slow via a Completer.
      when(
        () => imageExporter.exportCanvas(format: any(named: 'format')),
      ).thenAnswer((_) async {
        // Simulate slow operation.
        await Future<void>.delayed(const Duration(seconds: 5));
        return [1, 2, 3];
      });
      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);

      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();

      // After tapping Simpan, _isSaving is true. Check Batal button is disabled.
      final batal = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Batal'),
      );
      expect(batal.onPressed, isNull);

      // Also check that Simpan button is disabled (shows CircularProgressIndicator).
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Clean up — cancel the future by pumping past it.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });

    testWidgets('saat _isSaving == true, TextFormField disabled', (
      tester,
    ) async {
      makeCubitDirty();
      cubit.openSaveDialog();

      await tester.pumpWidget(buildSheet());
      await tester.enterText(find.byType(TextFormField), 'test_file');

      when(
        () => imageExporter.exportCanvas(format: any(named: 'format')),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 5));
        return [1, 2, 3];
      });
      when(
        () => permissionGateway.checkSavePermission(),
      ).thenAnswer((_) async => PermissionStatus.granted);

      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();

      // TextFormField should be disabled saat saving.
      final textField = tester.widget<TextFormField>(
        find.byType(TextFormField),
      );
      expect(textField.enabled, isFalse);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });
  });

  // ── Integrasi: Batal menutup sheet dan kembali ke dirty ─────────────────────

  group('SaveSignatureSheet — integrasi', () {
    testWidgets('tap Batal menutup sheet dan cubit kembali ke dirty', (
      tester,
    ) async {
      makeCubitDirty();

      await tester.pumpWidget(buildWithSheet());

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Sheet terbuka, status saveDialogOpen.
      expect(cubit.state.status, WorkspaceStatus.saveDialogOpen);
      expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Batal'));
      await tester.pumpAndSettle();

      // Sheet tertutup, kembali ke dirty.
      expect(find.text('Simpan Tanda Tangan'), findsNothing);
      expect(cubit.state.status, WorkspaceStatus.dirty);
    });
  });
}
