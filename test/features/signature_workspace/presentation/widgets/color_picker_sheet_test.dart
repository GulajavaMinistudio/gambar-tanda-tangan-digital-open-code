import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/color_picker_sheet.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Render [ColorPickerSheet] langsung sebagai body.
  ///
  /// Digunakan untuk structure tests yang tidak memerlukan Navigator.pop
  /// (TASK-011).
  Widget buildSheet({
    Color currentColor = const Color(0xFF000000),
    ValueChanged<Color>? onColorSelected,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ColorPickerSheet(
          currentColor: currentColor,
          onColorSelected: onColorSelected ?? (_) {},
        ),
      ),
    );
  }

  /// Render sheet melalui [showModalBottomSheet].
  ///
  /// Digunakan untuk interaction tests yang menguji Navigator.pop setelah
  /// pilihan warna (TASK-012). Tap tombol "open" terlebih dahulu untuk
  /// menampilkan sheet.
  Widget buildWithSheet({
    Color currentColor = const Color(0xFF000000),
    ValueChanged<Color>? onColorSelected,
  }) {
    return MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showModalBottomSheet<void>(
              context: ctx,
              builder: (_) => ColorPickerSheet(
                currentColor: currentColor,
                onColorSelected: onColorSelected ?? (_) {},
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  // ── TASK-011: Struktur sheet ───────────────────────────────────────────────

  group('ColorPickerSheet — struktur (TASK-011)', () {
    testWidgets('(a) title "Pilih Warna" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.text('Pilih Warna'), findsOneWidget);
    });

    testWidgets(
      '(b) subtitle "Warna baru berlaku untuk goresan berikutnya" ditampilkan',
      (tester) async {
        await tester.pumpWidget(buildSheet());

        expect(
          find.text('Warna baru berlaku untuk goresan berikutnya'),
          findsOneWidget,
        );
      },
    );

    testWidgets('(c) tepat 22 color circles ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      // Setiap _ColorCircle merender satu InkWell di dalam Wrap.
      final circles = find.descendant(
        of: find.byType(Wrap),
        matching: find.byType(InkWell),
      );
      expect(circles, findsNWidgets(22));
    });

    testWidgets(
      '(d) warna aktif menampilkan indikator Icons.check tepat satu kali',
      (tester) async {
        // currentColor Hitam (0xFF000000) cocok dengan preset index-0.
        await tester.pumpWidget(
          buildSheet(currentColor: const Color(0xFF000000)),
        );

        // Hanya satu lingkaran yang menampilkan ikon check.
        expect(find.byIcon(Icons.check), findsOneWidget);
      },
    );

    testWidgets(
      'warna tidak ada di presets tidak menampilkan indikator check',
      (tester) async {
        // Warna 0xFF112233 bukan bagian dari ColorPresetCatalog.presets.
        await tester.pumpWidget(
          buildSheet(currentColor: const Color(0xFF112233)),
        );

        expect(find.byIcon(Icons.check), findsNothing);
      },
    );

    testWidgets('tombol "Tutup" ditampilkan', (tester) async {
      await tester.pumpWidget(buildSheet());

      expect(find.widgetWithText(TextButton, 'Tutup'), findsOneWidget);
    });
  });

  // ── TASK-012: Interaksi callback ──────────────────────────────────────────

  group('ColorPickerSheet — interaksi callback (TASK-012)', () {
    testWidgets(
      'tap warna Merah memanggil onColorSelected dengan Color(0xFFF44336)',
      (tester) async {
        Color? selected;

        await tester.pumpWidget(
          buildWithSheet(
            currentColor: const Color(0xFF000000),
            onColorSelected: (color) => selected = color,
          ),
        );

        // Buka sheet melalui showModalBottomSheet.
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        // Pastikan sheet sudah tampil.
        expect(find.text('Pilih Warna'), findsOneWidget);

        // Tap lingkaran warna Merah (Semantics label = 'Merah').
        await tester.tap(find.bySemanticsLabel('Merah'));
        await tester.pumpAndSettle();

        // Callback harus dipanggil dengan warna merah (REQ-CAN-014, index 2).
        expect(selected, equals(const Color(0xFFF44336)));
      },
    );

    testWidgets(
      'setelah tap warna preset, sheet otomatis tertutup (ASSUMPTION-002)',
      (tester) async {
        await tester.pumpWidget(
          buildWithSheet(currentColor: const Color(0xFF000000)),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('Pilih Warna'), findsOneWidget);

        // Tap sembarang warna — sheet harus tertutup.
        await tester.tap(find.bySemanticsLabel('Merah'));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Warna'), findsNothing);
      },
    );
  });

  // ── TASK-013: Integration test dari workspace (opsional) ─────────────────

  group('ColorPickerSheet — integrasi workspace (TASK-013)', () {
    testWidgets(
      'tap tombol "Warna" di workspace menampilkan ColorPickerSheet',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: SignatureWorkspacePage()),
        );

        // Scaffold workspace sudah tampil.
        expect(find.widgetWithText(TextButton, 'Warna'), findsOneWidget);

        // Tap tombol "Warna" di ActionRow.
        await tester.tap(find.widgetWithText(TextButton, 'Warna'));
        await tester.pumpAndSettle();

        // ColorPickerSheet harus muncul dengan title yang benar.
        expect(find.text('Pilih Warna'), findsOneWidget);
        expect(
          find.text('Warna baru berlaku untuk goresan berikutnya'),
          findsOneWidget,
        );
      },
    );
  });
}
