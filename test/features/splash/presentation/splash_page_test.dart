import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ttd_digital/src/app/route_names.dart';
import 'package:ttd_digital/src/app/theme/app_theme.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/splash/presentation/splash_page.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> drainSplashTimer(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Widget buildTestApp() {
    return MaterialApp(
      theme: AppTheme.light(),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashPage(),
        AppRoutes.menu: (_) => const MainMenuPage(),
      },
    );
  }

  group('SplashPage', () {
    testWidgets('menampilkan logo asset placeholder', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final imageFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/logo_placeholder.png',
      );

      expect(imageFinder, findsOneWidget);

      await drainSplashTimer(tester);
    });

    testWidgets('menampilkan title dan subtitle sesuai spec', (tester) async {
      await tester.pumpWidget(buildTestApp());

      final titleFinder = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText() == 'Tanda Tangan Digital',
      );

      expect(titleFinder, findsOneWidget);
      expect(find.text('Buat tanda tangan dengan cepat'), findsOneWidget);

      await drainSplashTimer(tester);
    });

    testWidgets('menampilkan loading indicator', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await drainSplashTimer(tester);
    });

    testWidgets('auto-navigate ke route menu setelah 2 detik', (tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.text('Buat Tanda Tangan'), findsNothing);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Buat Tanda Tangan'), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });
  });
}
