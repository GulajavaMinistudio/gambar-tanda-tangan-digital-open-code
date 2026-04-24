import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/help/presentation/help_sheet.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Render [HelpSheet] langsung sebagai body, tanpa Navigator sheet.
  ///
  /// Digunakan untuk structure tests yang tidak memerlukan Navigator.pop
  /// (TEST-001).
  Widget buildSheet() {
    return const MaterialApp(home: Scaffold(body: HelpSheet()));
  }

  /// Render [HelpSheet] melalui [showModalBottomSheet].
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
              builder: (_) => const HelpSheet(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  // ── TASK-013 (a): Title ───────────────────────────────────────────────────

  group('HelpSheet — struktur (TASK-013)', () {
    testWidgets('(a) title "Bantuan" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Bantuan'), findsOneWidget);
    });

    testWidgets('(a) subtitle "Cara memakai aplikasi" ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Cara memakai aplikasi'), findsOneWidget);
    });

    // ── TASK-013 (b): 4 langkah ─────────────────────────────────────────────

    testWidgets('(b) langkah 1 "Buka workspace" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Buka workspace'), findsOneWidget);
    });

    testWidgets('(b) langkah 2 "Gambar tanda tangan" ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Gambar tanda tangan'), findsOneWidget);
    });

    testWidgets('(b) langkah 3 "Pilih warna jika perlu" ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Pilih warna jika perlu'), findsOneWidget);
    });

    testWidgets('(b) langkah 4 "Simpan sebagai JPG atau PNG" ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Simpan sebagai JPG atau PNG'), findsOneWidget);
    });

    testWidgets('(b) tepat 4 CircleAvatar nomor urut ditampilkan', (
      tester,
    ) async {
      await tester.pumpWidget(buildSheet());

      // Setiap _HelpStep merender satu CircleAvatar sebagai leading ListTile.
      expect(find.byType(CircleAvatar), findsNWidgets(4));
    });

    // ── TASK-013 (c): Tombol Tutup ───────────────────────────────────────────

    testWidgets('(c) button "Tutup" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.widgetWithText(TextButton, 'Tutup'), findsOneWidget);
    });
  });

  group('HelpSheet — interaksi (TASK-013)', () {
    testWidgets('(c) tap "Tutup" menutup sheet melalui Navigator.pop', (
      tester,
    ) async {
      // Set layar ke dimensi phone yang cukup agar konten HelpSheet
      // (header + 4 ListTile + button ≈ 372dp) muat dalam default bottom
      // sheet height (9/16 × 1600 = 900dp) tanpa perlu isScrollControlled.
      // Pattern: lihat memory.instructions.md §Flutter Testing Patterns.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildWithSheet());

      // Buka sheet.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Sheet terlihat.
      expect(find.text('Bantuan'), findsOneWidget);

      // Tap tombol Tutup.
      await tester.tap(find.widgetWithText(TextButton, 'Tutup'));
      await tester.pumpAndSettle();

      // Sheet sudah tertutup.
      expect(find.text('Bantuan'), findsNothing);
    });
  });
}
