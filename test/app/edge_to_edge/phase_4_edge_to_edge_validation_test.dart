import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ttd_digital/src/app/route_names.dart';
import 'package:ttd_digital/src/app/theme/app_theme.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/save_signature_use_case.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/domain.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart';
import 'package:ttd_digital/src/features/splash/presentation/splash_page.dart';

class _NoopPermissionGateway implements PermissionGateway {
  @override
  Future<PermissionStatus> checkSavePermission() async {
    return PermissionStatus.granted;
  }

  @override
  Future<PermissionStatus> requestSavePermission() async {
    return PermissionStatus.granted;
  }
}

class _NoopMediaStorageGateway implements MediaStorageGateway {
  @override
  Future<bool> fileExists(String fullName) async {
    return false;
  }

  @override
  Future<StorageResult> saveImage({
    required String fileName,
    required String extension,
    required List<int> bytes,
    required String mimeType,
  }) async {
    return StorageResult(
      finalFileName: '$fileName$extension',
      outputFormat: extension == '.png' ? ExportFormat.png : ExportFormat.jpg,
      resultUri: 'content://test/$fileName$extension',
    );
  }
}

class _FixedTimeProvider implements TimeProvider {
  @override
  DateTime now() {
    return DateTime(2026, 4, 1, 12, 0, 0);
  }
}

class _NoopImageExporter implements ImageExporter {
  @override
  Future<List<int>> exportCanvas({required ExportFormat format}) async {
    return <int>[1, 2, 3, 4];
  }
}

const Size _logicalSize = Size(360, 800);
const EdgeInsets _api35Insets = EdgeInsets.only(top: 24, bottom: 16);
const EdgeInsets _api28Insets = EdgeInsets.only(top: 24);
const EdgeInsets _keyboardInsets = EdgeInsets.only(bottom: 320);

Future<void> _pumpWithInsets(
  WidgetTester tester, {
  required Widget child,
  required EdgeInsets padding,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = _logicalSize;
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = FakeViewPadding(
    left: padding.left,
    top: padding.top,
    right: padding.right,
    bottom: padding.bottom,
  );
  tester.view.viewPadding = FakeViewPadding(
    left: padding.left,
    top: padding.top,
    right: padding.right,
    bottom: padding.bottom,
  );
  tester.view.viewInsets = FakeViewPadding(
    left: viewInsets.left,
    top: viewInsets.top,
    right: viewInsets.right,
    bottom: viewInsets.bottom,
  );
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: child));
}

Future<void> _pumpSplashWithInsets(
  WidgetTester tester, {
  required EdgeInsets padding,
}) async {
  tester.view.physicalSize = _logicalSize;
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = FakeViewPadding(
    left: padding.left,
    top: padding.top,
    right: padding.right,
    bottom: padding.bottom,
  );
  tester.view.viewPadding = FakeViewPadding(
    left: padding.left,
    top: padding.top,
    right: padding.right,
    bottom: padding.bottom,
  );
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashPage(),
        AppRoutes.menu: (_) => const MainMenuPage(),
      },
    ),
  );
}

Finder _splashTitleFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is RichText && widget.text.toPlainText() == 'Tanda Tangan Digital',
);

Widget _buildSaveSheetLauncher(WorkspaceCubit cubit) {
  final saveUseCase = SaveSignatureUseCase(
    permissionGateway: _NoopPermissionGateway(),
    mediaStorageGateway: _NoopMediaStorageGateway(),
    timeProvider: _FixedTimeProvider(),
    imageExporter: _NoopImageExporter(),
    fileNameValidator: const FileNameValidator(),
    collisionResolver: const CollisionResolver(),
  );

  return Scaffold(
    body: Builder(
      builder: (ctx) => ElevatedButton(
        onPressed: () {
          cubit.openSaveDialog();
          showModalBottomSheet<void>(
            context: ctx,
            isScrollControlled: true,
            isDismissible: false,
            enableDrag: false,
            builder: (_) =>
                SaveSignatureSheet(cubit: cubit, saveUseCase: saveUseCase),
          );
        },
        child: const Text('open'),
      ),
    ),
  );
}

Future<void> _drainSplashTimer(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final safeAreaFinder = find.byType(SafeArea);
  final saveSheetScrollViewFinder = find.descendant(
    of: find.byType(SaveSignatureSheet),
    matching: find.byType(SingleChildScrollView),
  );

  group('Phase 4 — TASK-013 API 35 edge-to-edge validation', () {
    testWidgets('MainMenuPage aman pada inset profile API 35-like', (
      tester,
    ) async {
      await _pumpWithInsets(
        tester,
        child: const MainMenuPage(),
        padding: _api35Insets,
      );
      await tester.pumpAndSettle();

      expect(safeAreaFinder, findsAtLeastNWidgets(1));
      await tester.ensureVisible(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Tanda Tangan Digital'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('SignatureWorkspacePage aman pada inset profile API 35-like', (
      tester,
    ) async {
      await _pumpWithInsets(
        tester,
        child: const SignatureWorkspacePage(),
        padding: _api35Insets,
      );
      await tester.pumpAndSettle();

      expect(safeAreaFinder, findsAtLeastNWidgets(1));
      expect(
        find.text('Tulis tanda tangan Anda pada area di bawah'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextButton, 'Warna'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SplashPage aman pada inset profile API 35-like', (
      tester,
    ) async {
      await _pumpSplashWithInsets(tester, padding: _api35Insets);
      await tester.pump();

      expect(safeAreaFinder, findsAtLeastNWidgets(1));
      expect(_splashTitleFinder(), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _drainSplashTimer(tester);
    });
  });

  group('Phase 4 — TASK-014 API 28 pre-edge-to-edge validation', () {
    testWidgets('MainMenuPage tetap normal pada inset profile API 28-like', (
      tester,
    ) async {
      await _pumpWithInsets(
        tester,
        child: const MainMenuPage(),
        padding: _api28Insets,
      );
      await tester.pumpAndSettle();

      expect(safeAreaFinder, findsAtLeastNWidgets(1));
      expect(find.widgetWithText(FilledButton, 'Mulai'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'SignatureWorkspacePage tetap normal pada inset profile API 28-like',
      (tester) async {
        await _pumpWithInsets(
          tester,
          child: const SignatureWorkspacePage(),
          padding: _api28Insets,
        );
        await tester.pumpAndSettle();

        expect(safeAreaFinder, findsAtLeastNWidgets(1));
        expect(find.byType(TextButton), findsAtLeastNWidgets(3));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('SplashPage tetap normal pada inset profile API 28-like', (
      tester,
    ) async {
      await _pumpSplashWithInsets(tester, padding: _api28Insets);
      await tester.pump();

      expect(safeAreaFinder, findsAtLeastNWidgets(1));
      expect(_splashTitleFinder(), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _drainSplashTimer(tester);
    });
  });

  group('Phase 4 — TASK-015 keyboard visibility on SaveSignatureSheet', () {
    testWidgets('viewInsets keyboard diteruskan ke padding scroll sheet', (
      tester,
    ) async {
      final cubit = WorkspaceCubit();
      addTearDown(cubit.close);

      await _pumpWithInsets(
        tester,
        child: _buildSaveSheetLauncher(cubit),
        padding: _api35Insets,
        viewInsets: _keyboardInsets,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final scrollView = tester.widget<SingleChildScrollView>(
        saveSheetScrollViewFinder,
      );

      expect(scrollView.padding, const EdgeInsets.only(bottom: 320));
      expect(find.byType(TextFormField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'TextFormField tetap dapat difokuskan saat keyboard inset aktif',
      (tester) async {
        final cubit = WorkspaceCubit();
        addTearDown(cubit.close);

        await _pumpWithInsets(
          tester,
          child: _buildSaveSheetLauncher(cubit),
          padding: _api35Insets,
          viewInsets: _keyboardInsets,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(TextFormField));
        await tester.pumpAndSettle();

        expect(find.byType(TextFormField), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
