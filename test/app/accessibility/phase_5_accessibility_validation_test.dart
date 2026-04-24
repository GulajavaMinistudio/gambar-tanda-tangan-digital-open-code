import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/save_signature_use_case.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/domain.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/color_picker_sheet.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';

class _StubPermissionGateway implements PermissionGateway {
  @override
  Future<PermissionStatus> checkSavePermission() async =>
      PermissionStatus.granted;

  @override
  Future<PermissionStatus> requestSavePermission() async =>
      PermissionStatus.granted;
}

class _StubMediaStorageGateway implements MediaStorageGateway {
  @override
  Future<bool> fileExists(String fullName) async => false;

  @override
  Future<StorageResult> saveImage({
    required String fileName,
    required String extension,
    required List<int> bytes,
    required String mimeType,
  }) async => StorageResult(
    finalFileName: '$fileName$extension',
    outputFormat: extension == '.png' ? ExportFormat.png : ExportFormat.jpg,
    resultUri: 'content://test/$fileName$extension',
  );
}

class _StubTimeProvider implements TimeProvider {
  @override
  DateTime now() => DateTime(2026, 4, 1, 12);
}

class _StubImageExporter implements ImageExporter {
  @override
  Future<List<int>> exportCanvas({required ExportFormat format}) async =>
      const [1, 2, 3];
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  void setPhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  void setSystemTextScale(double scale) {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(binding.platformDispatcher.clearTextScaleFactorTestValue);
  }

  SaveSignatureUseCase buildSaveUseCase() {
    return SaveSignatureUseCase(
      permissionGateway: _StubPermissionGateway(),
      mediaStorageGateway: _StubMediaStorageGateway(),
      timeProvider: _StubTimeProvider(),
      imageExporter: _StubImageExporter(),
      fileNameValidator: const FileNameValidator(),
      collisionResolver: const CollisionResolver(),
    );
  }

  Widget buildMainMenuApp() {
    return const MaterialApp(home: MainMenuPage());
  }

  Widget buildWorkspaceApp() {
    return const MaterialApp(home: SignatureWorkspacePage());
  }

  Widget buildColorPickerApp() {
    return MaterialApp(
      home: Scaffold(
        body: ColorPickerSheet(
          currentColor: const Color(0xFF000000),
          onColorSelected: (_) {},
        ),
      ),
    );
  }

  Widget buildSaveSheetApp(WorkspaceCubit cubit) {
    return MaterialApp(
      home: Scaffold(
        body: SaveSignatureSheet(cubit: cubit, saveUseCase: buildSaveUseCase()),
      ),
    );
  }

  Future<void> makeWorkspaceDirty(WidgetTester tester) async {
    await tester.drag(find.byType(SignatureCanvas), const Offset(48, 16));
    await tester.pump();
  }

  Future<void> withSemantics(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await body();
    } finally {
      handle.dispose();
    }
  }

  group('Phase 5 — TASK-016 tap targets', () {
    testWidgets('MainMenuPage memenuhi android tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildMainMenuApp());
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });

    testWidgets('Action row workspace memenuhi android tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildWorkspaceApp());
        await tester.pumpAndSettle();
        await makeWorkspaceDirty(tester);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });

    testWidgets('ColorPickerSheet memenuhi android tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildColorPickerApp());
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });

    testWidgets('SaveSignatureSheet memenuhi android tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildSaveSheetApp(cubit));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    });
  });

  group('Phase 5 — TASK-017 text scaling', () {
    testWidgets('MainMenuPage tetap stabil pada text scale 2.0', (
      tester,
    ) async {
      setPhoneViewport(tester);
      setSystemTextScale(2.0);

      await tester.pumpWidget(buildMainMenuApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Lihat Bantuan'), findsOneWidget);
    });

    testWidgets('SignatureWorkspacePage tetap stabil pada text scale 2.0', (
      tester,
    ) async {
      setPhoneViewport(tester);
      setSystemTextScale(2.0);

      await tester.pumpWidget(buildWorkspaceApp());
      await tester.pumpAndSettle();
      await makeWorkspaceDirty(tester);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Warna'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
    });

    testWidgets('SaveSignatureSheet tetap stabil pada text scale 2.0', (
      tester,
    ) async {
      setPhoneViewport(tester);
      setSystemTextScale(2.0);
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(buildSaveSheetApp(cubit));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Nama file'), findsOneWidget);
      expect(find.text('JPG — latar putih'), findsOneWidget);
      expect(find.text('PNG — latar transparan'), findsOneWidget);
    });
  });

  group('Phase 5 — TASK-018 semantics', () {
    testWidgets('canvas area memiliki label semantics yang jelas', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildWorkspaceApp());
        await tester.pumpAndSettle();

        final canvasSemanticsFinder = find.bySemanticsLabel(
          'Area canvas tanda tangan',
        );

        expect(canvasSemanticsFinder, findsOneWidget);
        expect(
          tester.getSemantics(canvasSemanticsFinder),
          matchesSemantics(
            label: 'Area canvas tanda tangan',
            hint: 'Geser jari untuk mulai menggambar tanda tangan',
          ),
        );
      });
    });

    testWidgets('MainMenuPage memenuhi labeled tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildMainMenuApp());
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('workspace memenuhi labeled tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildWorkspaceApp());
        await tester.pumpAndSettle();
        await makeWorkspaceDirty(tester);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('ColorPickerSheet memenuhi labeled tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildColorPickerApp());
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Hitam, dipilih'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });

    testWidgets('SaveSignatureSheet memenuhi labeled tap target guideline', (
      tester,
    ) async {
      setPhoneViewport(tester);
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);

      await withSemantics(tester, () async {
        await tester.pumpWidget(buildSaveSheetApp(cubit));
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel(RegExp('Nama file')), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    });
  });
}
