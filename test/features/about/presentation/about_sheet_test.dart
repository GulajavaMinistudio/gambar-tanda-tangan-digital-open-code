import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/about/presentation/about_sheet.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Render [AboutSheet] langsung sebagai body, tanpa Navigator sheet.
  ///
  /// Digunakan untuk structure tests yang tidak memerlukan Navigator.pop
  /// (TEST-002).
  Widget buildSheet() {
    return const MaterialApp(home: Scaffold(body: AboutSheet()));
  }

  /// Render [AboutSheet] melalui [showModalBottomSheet].
  ///
  /// Digunakan untuk interaction test yang menguji tap tombol "Tutup"
  /// menutup sheet via Navigator.pop (TEST-003).
  Widget buildWithSheet() {
    return MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showModalBottomSheet<void>(
              context: ctx,
              builder: (_) => const AboutSheet(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  // ── TASK-014: Struktur ────────────────────────────────────────────────────

  group('AboutSheet — struktur (TASK-014)', () {
    testWidgets('(a) title "Tentang Aplikasi" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Tentang Aplikasi'), findsOneWidget);
    });

    testWidgets('(b) nama aplikasi "Tanda Tangan Digital" ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Tanda Tangan Digital'), findsOneWidget);
    });

    testWidgets('(c) versi "v1.0.0" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('v1.0.0'), findsOneWidget);
    });

    testWidgets('(c-extra) deskripsi singkat aplikasi ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(
        find.textContaining('Aplikasi utilitas untuk membuat tanda tangan'),
        findsOneWidget,
      );
    });

    testWidgets('(d) button "Tutup" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.widgetWithText(TextButton, 'Tutup'), findsOneWidget);
    });
  });

  // ── TASK-014 (d): Tutup tappable ─────────────────────────────────────────

  group('AboutSheet — interaksi (TASK-014)', () {
    testWidgets('(d) tap "Tutup" menutup sheet melalui Navigator.pop', (
      tester,
    ) async {
      await tester.pumpWidget(buildWithSheet());

      // Buka sheet.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Sheet terlihat.
      expect(find.text('Tentang Aplikasi'), findsOneWidget);

      // Tap tombol Tutup.
      await tester.tap(find.widgetWithText(TextButton, 'Tutup'));
      await tester.pumpAndSettle();

      // Sheet sudah tertutup.
      expect(find.text('Tentang Aplikasi'), findsNothing);
    });
  });
}
