import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ttd_digital/src/app/route_names.dart';
import 'package:ttd_digital/src/app/theme/app_theme.dart';
import 'package:ttd_digital/src/features/about/presentation/about_sheet.dart';
import 'package:ttd_digital/src/features/help/presentation/help_sheet.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/save_signature_use_case.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/domain.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/color_picker_sheet.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';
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

const Size _smartphoneSize = Size(360, 800);
const Size _tabletSize = Size(800, 1280);

Future<void> _pumpAtSize(
  WidgetTester tester, {
  required Size logicalSize,
  required Widget child,
}) async {
  tester.view.physicalSize = logicalSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(child);
}

Finder _constrainedBoxWithMaxWidth(double maxWidth) => find.byWidgetPredicate(
  (widget) =>
      widget is ConstrainedBox && widget.constraints.maxWidth == maxWidth,
);

Finder _splashTitleFinder() => find.byWidgetPredicate(
  (widget) =>
      widget is RichText && widget.text.toPlainText() == 'Tanda Tangan Digital',
);

Widget _buildMainMenuApp() {
  return MaterialApp(theme: AppTheme.light(), home: const MainMenuPage());
}

Widget _buildWorkspaceApp() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const SignatureWorkspacePage(),
  );
}

Widget _buildSplashApp() {
  return MaterialApp(
    theme: AppTheme.light(),
    initialRoute: AppRoutes.splash,
    routes: {
      AppRoutes.splash: (_) => const SplashPage(),
      AppRoutes.menu: (_) => const MainMenuPage(),
    },
  );
}

Widget _buildHelpSheetApp() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const Scaffold(body: HelpSheet()),
  );
}

Widget _buildAboutSheetApp() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: const Scaffold(body: AboutSheet()),
  );
}

Widget _buildColorPickerSheetApp() {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: ColorPickerSheet(
        currentColor: const Color(0xFF000000),
        onColorSelected: (_) {},
      ),
    ),
  );
}

Widget _buildSaveSheetApp(WorkspaceCubit cubit) {
  final saveUseCase = SaveSignatureUseCase(
    permissionGateway: _NoopPermissionGateway(),
    mediaStorageGateway: _NoopMediaStorageGateway(),
    timeProvider: _FixedTimeProvider(),
    imageExporter: _NoopImageExporter(),
    fileNameValidator: const FileNameValidator(),
    collisionResolver: const CollisionResolver(),
  );

  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: SaveSignatureSheet(cubit: cubit, saveUseCase: saveUseCase),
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

  group('Phase 3 — TASK-009 MainMenuPage responsive', () {
    testWidgets('smartphone 360dp: hero, CTA, support terbaca tanpa overflow', (
      tester,
    ) async {
      await _pumpAtSize(
        tester,
        logicalSize: _smartphoneSize,
        child: _buildMainMenuApp(),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Buat tanda tangan dengan cepat dan ringan'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Mulai'), findsOneWidget);

      await tester.ensureVisible(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();

      expect(find.text('Cara pakai singkat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet 800dp: konten main menu dibatasi 720dp dan terpusat', (
      tester,
    ) async {
      await _pumpAtSize(
        tester,
        logicalSize: _tabletSize,
        child: _buildMainMenuApp(),
      );
      await tester.pumpAndSettle();

      expect(_constrainedBoxWithMaxWidth(720), findsOneWidget);

      final scrollView = find.byType(SingleChildScrollView).first;
      expect(tester.getSize(scrollView).width, 720);
      expect(tester.getTopLeft(scrollView).dx, closeTo(40, 0.1));
      expect(tester.takeException(), isNull);
    });
  });

  group('Phase 3 — TASK-010 SignatureWorkspacePage responsive', () {
    testWidgets(
      'smartphone 360dp: canvas dominan, action row terlihat, tanpa overflow',
      (tester) async {
        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildWorkspaceApp(),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SignatureCanvas), findsOneWidget);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Warna'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Simpan'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Hapus'), findsOneWidget);
        expect(
          tester.getSize(find.byType(SignatureCanvas)).height,
          greaterThan(250),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tablet 800dp: workspace memakai max width 840dp dan layout tetap stabil',
      (tester) async {
        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildWorkspaceApp(),
        );
        await tester.pumpAndSettle();

        expect(_constrainedBoxWithMaxWidth(840), findsOneWidget);
        expect(find.byType(SignatureCanvas), findsOneWidget);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
        expect(
          tester.getSize(find.byType(SignatureCanvas)).height,
          greaterThan(400),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase 3 — TASK-011 Bottom sheets responsive', () {
    testWidgets(
      'smartphone 360dp: Color Picker, Save, Help, About tetap terbaca tanpa overflow',
      (tester) async {
        final cubit = WorkspaceCubit();
        addTearDown(cubit.close);

        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildColorPickerSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pilih Warna'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildSaveSheetApp(cubit),
        );
        await tester.pumpAndSettle();
        expect(find.text('Simpan Tanda Tangan'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildHelpSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bantuan'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildAboutSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tentang Aplikasi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tablet 800dp: semua bottom sheet memakai contract max width 560dp',
      (tester) async {
        final cubit = WorkspaceCubit();
        addTearDown(cubit.close);

        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildColorPickerSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(_constrainedBoxWithMaxWidth(560), findsOneWidget);

        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildSaveSheetApp(cubit),
        );
        await tester.pumpAndSettle();
        expect(_constrainedBoxWithMaxWidth(560), findsOneWidget);

        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildHelpSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(_constrainedBoxWithMaxWidth(560), findsOneWidget);

        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildAboutSheetApp(),
        );
        await tester.pumpAndSettle();
        expect(_constrainedBoxWithMaxWidth(560), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase 3 — TASK-012 SplashPage responsive', () {
    testWidgets(
      'smartphone 360dp: splash content centered dan loading terlihat',
      (tester) async {
        await _pumpAtSize(
          tester,
          logicalSize: _smartphoneSize,
          child: _buildSplashApp(),
        );
        await tester.pump();

        expect(_splashTitleFinder(), findsOneWidget);
        expect(find.text('Buat tanda tangan dengan cepat'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(
          tester.getCenter(find.byType(LinearProgressIndicator)).dx,
          closeTo(180, 0.5),
        );
        expect(tester.takeException(), isNull);

        await _drainSplashTimer(tester);
      },
    );

    testWidgets(
      'tablet 800dp: splash memakai max width 720dp dan konten tetap centered',
      (tester) async {
        await _pumpAtSize(
          tester,
          logicalSize: _tabletSize,
          child: _buildSplashApp(),
        );
        await tester.pump();

        expect(_constrainedBoxWithMaxWidth(720), findsOneWidget);
        expect(_splashTitleFinder(), findsOneWidget);
        expect(
          tester.getCenter(find.byType(LinearProgressIndicator)).dx,
          closeTo(400, 0.5),
        );
        expect(tester.takeException(), isNull);

        await _drainSplashTimer(tester);
      },
    );
  });
}
