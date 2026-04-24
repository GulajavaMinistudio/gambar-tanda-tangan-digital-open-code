import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/app/route_names.dart';
import 'package:ttd_digital/src/features/main_menu/presentation/main_menu_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/splash/presentation/splash_page.dart';

/// Helper: bungkus MaterialApp dengan routes lengkap untuk test navigasi.
Widget _buildTestApp({String initialRoute = AppRoutes.splash}) {
  return MaterialApp(
    initialRoute: initialRoute,
    routes: {
      AppRoutes.splash: (_) => const SplashPage(),
      AppRoutes.menu: (_) => const MainMenuPage(),
      AppRoutes.workspace: (_) => const SignatureWorkspacePage(),
    },
  );
}

void main() {
  group('SplashPage — auto-navigation', () {
    testWidgets('auto-navigates ke MainMenuPage setelah splash duration', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());

      // Awal: SplashPage tampil — loading indicator dan subtitle ada.
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Buat tanda tangan dengan cepat'), findsOneWidget);
      expect(find.text('Buat Tanda Tangan'), findsNothing);

      // Advance timer 2 detik (splash duration).
      await tester.pump(const Duration(seconds: 2));
      // Settle animasi route transition.
      await tester.pumpAndSettle();

      // Setelah navigasi: MainMenuPage tampil, splash content tidak ada.
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Buat tanda tangan dengan cepat'), findsNothing);
      expect(find.text('Buat Tanda Tangan'), findsOneWidget);
    });

    testWidgets(
      'splash tidak masuk back stack — back tidak kembali ke splash',
      (tester) async {
        await tester.pumpWidget(_buildTestApp());

        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        // Sudah di MainMenuPage. Simulasi back gesture.
        final bool didPop = await tester.binding.handlePopRoute();

        // Back dari MainMenuPage seharusnya false (tidak ada splash di stack).
        expect(didPop, isFalse);
        expect(find.text('Buat Tanda Tangan'), findsOneWidget);
      },
    );
  });

  group('MainMenuPage — navigasi ke workspace', () {
    testWidgets('tap tombol Mulai membuka SignatureWorkspacePage', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.menu));

      expect(find.text('Buat Tanda Tangan'), findsOneWidget);

      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();

      // Workspace page diidentifikasi via AppBar title 'Tanda Tangan'.
      expect(find.text('Tanda Tangan'), findsOneWidget);
      expect(find.text('Buat Tanda Tangan'), findsNothing);
    });
  });

  group('SignatureWorkspacePage — back navigation', () {
    testWidgets('back button AppBar kembali ke MainMenuPage', (tester) async {
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.menu));

      // Navigate ke workspace via tombol "Mulai".
      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      expect(find.text('Tanda Tangan'), findsOneWidget);

      // Tap leading back button di AppBar.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Kembali ke MainMenuPage.
      expect(find.text('Buat Tanda Tangan'), findsOneWidget);
      expect(find.text('Tanda Tangan'), findsNothing);
    });

    testWidgets('back gesture Android kembali ke MainMenuPage', (tester) async {
      await tester.pumpWidget(_buildTestApp(initialRoute: AppRoutes.menu));

      // Navigate ke workspace via tombol "Mulai".
      await tester.tap(find.text('Mulai'));
      await tester.pumpAndSettle();
      expect(find.text('Tanda Tangan'), findsOneWidget);

      // Simulasi back gesture sistem Android.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      // Kembali ke MainMenuPage.
      expect(find.text('Buat Tanda Tangan'), findsOneWidget);
      expect(find.text('Tanda Tangan'), findsNothing);
    });
  });
}
