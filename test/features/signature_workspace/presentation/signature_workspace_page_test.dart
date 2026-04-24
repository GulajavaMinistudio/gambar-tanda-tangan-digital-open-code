import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/signature_workspace_page.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Widget buildTestApp() {
    return const MaterialApp(home: SignatureWorkspacePage());
  }

  Finder findCanvasGestureDetector() {
    return find.descendant(
      of: find.byType(SignatureCanvas),
      matching: find.byType(GestureDetector),
    );
  }

  TextButton textButton(WidgetTester tester, String label) {
    return tester.widget<TextButton>(find.widgetWithText(TextButton, label));
  }

  Future<void> drawSignature(WidgetTester tester) async {
    final gestureDetector = findCanvasGestureDetector();
    final start = tester.getTopLeft(gestureDetector) + const Offset(40, 40);
    final end = start + const Offset(80, 30);

    final gesture = await tester.startGesture(start);
    await gesture.moveTo(end);
    await gesture.up();
    await tester.pump();
  }

  group('SignatureWorkspacePage — widget state', () {
    testWidgets(
      'empty state menampilkan placeholder, Simpan dan Hapus nonaktif, Warna aktif',
      (tester) async {
        await tester.pumpWidget(buildTestApp());

        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
        expect(textButton(tester, 'Simpan').onPressed, isNull);
        expect(textButton(tester, 'Hapus').onPressed, isNull);
        expect(textButton(tester, 'Warna').onPressed, isNotNull);
      },
    );

    testWidgets(
      'gesture pada canvas menyembunyikan placeholder dan mengaktifkan Simpan serta Hapus',
      (tester) async {
        await tester.pumpWidget(buildTestApp());

        await drawSignature(tester);

        expect(find.text('Belum ada tanda tangan pada canvas'), findsNothing);
        expect(textButton(tester, 'Simpan').onPressed, isNotNull);
        expect(textButton(tester, 'Hapus').onPressed, isNotNull);
      },
    );

    testWidgets(
      'tap Hapus saat dirty membuka dialog konfirmasi dan setelah konfirmasi placeholder kembali',
      (tester) async {
        await tester.pumpWidget(buildTestApp());
        await drawSignature(tester);

        await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Hapus tanda tangan?'), findsOneWidget);
        expect(
          find.text(
            'Canvas akan dikosongkan. Tanda tangan yang belum disimpan tidak dapat dikembalikan.',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Hapus'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
        expect(textButton(tester, 'Simpan').onPressed, isNull);
        expect(textButton(tester, 'Hapus').onPressed, isNull);
      },
    );
  });
}
