import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/app/route_names.dart';
import 'package:ttd_digital/src/features/about/presentation/about_sheet.dart';
import 'package:ttd_digital/src/features/help/presentation/help_sheet.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';

class MockNavigatorObserver extends Mock implements NavigatorObserver {}

class FakeRoute extends Fake implements Route<dynamic> {}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(FakeRoute());
  });

  /// Helper: bungkus MainMenuPage dalam MaterialApp dengan routes dan observer.
  Widget buildTestApp({NavigatorObserver? observer}) {
    return MaterialApp(
      home: const MainMenuPage(),
      navigatorObservers: [?observer],
      routes: {AppRoutes.workspace: (_) => const SignatureWorkspacePage()},
    );
  }

  group('MainMenuPage — widget structure (TASK-013)', () {
    testWidgets('AppBar title "Tanda Tangan Digital" ada', (tester) async {
      await tester.pumpWidget(buildTestApp());

      // AppBar berisi title yang benar.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Tanda Tangan Digital'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('hero card berisi title dan subtitle', (tester) async {
      await tester.pumpWidget(buildTestApp());

      // Hero card title — headlineMedium.
      expect(find.text('Tanda Tangan Digital'), findsAtLeast(1));
      // Hero card subtitle.
      expect(
        find.text('Buat tanda tangan dengan cepat dan ringan'),
        findsOneWidget,
      );
      // Hero card icon.
      expect(find.byIcon(Icons.draw_rounded), findsOneWidget);
    });

    testWidgets(
      'primary action card berisi title, subtitle, dan button Mulai',
      (tester) async {
        await tester.pumpWidget(buildTestApp());

        expect(find.text('Buat Tanda Tangan'), findsOneWidget);
        expect(find.text('Mulai menggambar di workspace'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Mulai'), findsOneWidget);
      },
    );

    testWidgets(
      'support card berisi button Lihat Bantuan dan Tentang Aplikasi',
      (tester) async {
        await tester.pumpWidget(buildTestApp());

        expect(find.text('Bantuan'), findsOneWidget);
        expect(find.text('Cara pakai singkat'), findsOneWidget);
        expect(
          find.widgetWithText(OutlinedButton, 'Lihat Bantuan'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(OutlinedButton, 'Tentang Aplikasi'),
          findsOneWidget,
        );
      },
    );
  });

  group('MainMenuPage — navigasi (TASK-014)', () {
    testWidgets('tap "Mulai" memicu pushNamed ke /workspace', (tester) async {
      final observer = MockNavigatorObserver();
      await tester.pumpWidget(buildTestApp(observer: observer));

      // Reset agar initial route push tidak ikut terhitung.
      reset(observer);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();

      // Verify pushNamed dipanggil sekali (workspace route).
      verify(() => observer.didPush(any(), any())).called(1);

      // Halaman workspace tampil.
      expect(find.byType(SignatureWorkspacePage), findsOneWidget);
    });
  });

  group('MainMenuPage — support sheets (Plan 12)', () {
    testWidgets('tap "Lihat Bantuan" membuka HelpSheet', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tester.ensureVisible(find.text('Lihat Bantuan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat Bantuan'));
      await tester.pumpAndSettle();

      expect(find.byType(HelpSheet), findsOneWidget);
    });

    testWidgets('tap "Tentang Aplikasi" membuka AboutSheet', (tester) async {
      await tester.pumpWidget(buildTestApp());

      await tester.ensureVisible(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();

      expect(find.byType(AboutSheet), findsOneWidget);
    });
  });
}
