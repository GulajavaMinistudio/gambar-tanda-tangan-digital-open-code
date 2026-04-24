import 'package:bloc_test/bloc_test.dart';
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

// ── Mocks ─────────────────────────────────────────────────────────────────────

class _MockPermissionGateway extends Mock implements PermissionGateway {}

class _MockMediaStorageGateway extends Mock implements MediaStorageGateway {}

class _MockTimeProvider extends Mock implements TimeProvider {}

class _MockImageExporter extends Mock implements ImageExporter {}

class _FakeSaveSignatureRequest extends Fake implements SaveSignatureRequest {}

/// TASK-007 — Save gagal (permission denied): canvas tetap ada,
/// feedback error tampil.
///
/// Diimplementasikan sebagai widget / bloc_test (GUD-001: evidence boleh
/// berupa unit test, bloc_test, widget test) karena mock [PermissionGateway]
/// tidak dapat disuntikkan ke integration test melalui platform channel
/// sungguhan (RISK-003).
///
/// Dua kelompok test:
/// 1. [bloc_test] — membuktikan [WorkspaceCubit] mempertahankan strokes dan
///    mengubah status ke [WorkspaceStatus.saveFailure] setelah kegagalan.
/// 2. Widget test — membuktikan [SaveSignatureSheet] meneruskan kegagalan
///    permission ke cubit dan menutup sheet (Navigator.pop).
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(_FakeSaveSignatureRequest());
    registerFallbackValue(ExportFormat.jpg);
  });

  // ── Helper: SaveSignatureUseCase dengan permission permanently denied ──────

  SaveSignatureUseCase buildPermissionDeniedUseCase() {
    final permissionGateway = _MockPermissionGateway();
    when(
      () => permissionGateway.checkSavePermission(),
    ).thenAnswer((_) async => PermissionStatus.permanentlyDenied);
    when(
      () => permissionGateway.requestSavePermission(),
    ).thenAnswer((_) async => PermissionStatus.permanentlyDenied);

    return SaveSignatureUseCase(
      permissionGateway: permissionGateway,
      mediaStorageGateway: _MockMediaStorageGateway(),
      timeProvider: _MockTimeProvider(),
      imageExporter: _MockImageExporter(),
      fileNameValidator: const FileNameValidator(),
      collisionResolver: const CollisionResolver(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Kelompok 1: bloc_test — state machine WorkspaceCubit
  // ─────────────────────────────────────────────────────────────────────────

  group('TASK-007 (bloc_test) — cubit state setelah saveFailed', () {
    const firstPoint = Offset(10, 20);
    const secondPoint = Offset(30, 40);

    blocTest<WorkspaceCubit, WorkspaceState>(
      'strokes tetap ada setelah saveFailed, status → saveFailure',
      build: WorkspaceCubit.new,
      act: (cubit) {
        cubit.startStroke(firstPoint);
        cubit.updateStroke(secondPoint);
        cubit.endStroke(); // → dirty, 1 stroke
        cubit.openSaveDialog(); // → saveDialogOpen
        cubit.startSaving(); // → saving
        cubit.saveFailed('Gagal menyimpan: permissionPermanentlyDenied');
      },
      verify: (cubit) {
        expect(cubit.state.status, WorkspaceStatus.saveFailure);
        expect(cubit.state.strokes, hasLength(1));
        expect(cubit.state.feedbackMessage, isNotNull);
        expect(
          cubit.state.feedbackMessage,
          contains('permissionPermanentlyDenied'),
        );
      },
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'setelah saveFailure, clearCanvas masih bisa dipanggil',
      build: WorkspaceCubit.new,
      act: (cubit) {
        cubit.startStroke(firstPoint);
        cubit.endStroke(); // → dirty
        cubit.openSaveDialog();
        cubit.startSaving();
        cubit.saveFailed('Gagal');
        // GUARD: dari saveFailure boleh clearCanvas
        cubit.clearCanvas();
      },
      verify: (cubit) {
        expect(cubit.state.status, WorkspaceStatus.empty);
        expect(cubit.state.strokes, isEmpty);
        expect(cubit.state.feedbackMessage, isNull);
      },
    );

    blocTest<WorkspaceCubit, WorkspaceState>(
      'setelah saveFailure, dismissFeedback → dirty, strokes tetap ada',
      build: WorkspaceCubit.new,
      act: (cubit) {
        cubit.startStroke(firstPoint);
        cubit.updateStroke(secondPoint);
        cubit.endStroke();
        cubit.openSaveDialog();
        cubit.startSaving();
        cubit.saveFailed('Gagal');
        cubit.dismissFeedback(); // user dismiss manual
      },
      verify: (cubit) {
        expect(cubit.state.status, WorkspaceStatus.dirty);
        expect(cubit.state.strokes, hasLength(1));
        expect(cubit.state.feedbackMessage, isNull);
      },
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Kelompok 2: widget test — SaveSignatureSheet + permission denied
  // ─────────────────────────────────────────────────────────────────────────

  group(
    'TASK-007 (widget test) — SaveSignatureSheet dengan permission denied',
    () {
      late WorkspaceCubit cubit;

      setUp(() {
        cubit = WorkspaceCubit();
        // Jadikan cubit dirty agar openSaveDialog bisa dipanggil.
        cubit.startStroke(const Offset(10, 10));
        cubit.endStroke();
      });

      tearDown(() async {
        await cubit.close();
      });

      Widget buildWithPermissionDeniedSheet() {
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
                    builder: (_) => SaveSignatureSheet(
                      cubit: cubit,
                      saveUseCase: buildPermissionDeniedUseCase(),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        );
      }

      testWidgets(
        'save dengan permission permanently denied → cubit saveFailure, '
        'sheet ditutup, strokes tetap ada',
        (tester) async {
          tester.view.physicalSize = const Size(800, 1600);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(buildWithPermissionDeniedSheet());

          // Buka sheet.
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
          expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

          // Isi nama file.
          await tester.enterText(find.byType(TextFormField), 'ttd_test');
          await tester.pump();

          // Scroll ke tombol Simpan (FilledButton) dan tap.
          final saveButton = find.widgetWithText(FilledButton, 'Simpan');
          await tester.ensureVisible(saveButton);
          await tester.pumpAndSettle();
          await tester.tap(saveButton);
          await tester.pumpAndSettle();

          // Sheet sudah ditutup.
          expect(find.text('Simpan Tanda Tangan'), findsNothing);

          // Cubit berada di saveFailure.
          expect(cubit.state.status, WorkspaceStatus.saveFailure);

          // Strokes tetap ada (canvas tidak di-reset saat save gagal).
          expect(cubit.state.strokes, hasLength(1));

          // Feedback message ada.
          expect(cubit.state.feedbackMessage, isNotNull);
        },
      );
    },
  );
}
