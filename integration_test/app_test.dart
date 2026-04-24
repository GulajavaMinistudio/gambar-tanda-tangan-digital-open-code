// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ttd_digital/main.dart' as app;
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';

/// Integration test suite — Plan 13 Phase 2.
///
/// Dijalankan pada device/emulator nyata via:
/// ```
/// flutter test integration_test/app_test.dart
/// ```
///
/// Skenario yang dicakup:
/// - TASK-004: Full save flow JPG (Splash → Menu → Workspace → Simpan)
/// - TASK-005: Full save flow PNG
/// - TASK-006: Clear canvas flow (draw → Hapus → konfirmasi → empty)
/// - TASK-008: Help & About sheet dapat diakses dari menu, tidak mengubah
///             navigasi ke workspace
///
/// Catatan: TASK-007 (mock permission denied) diimplementasikan sebagai
/// widget test di `test/.../save_permission_denied_test.dart` karena
/// memerlukan mock gateway — tidak mudah disimulasikan via platform channel
/// sungguhan (RISK-003, GUD-001).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Meluncurkan aplikasi dan menunggu splash selesai (2 detik) +
  /// auto-navigate ke main menu.
  Future<void> launchAndWaitForMenu(WidgetTester tester) async {
    app.main();
    // Tunggu frame awal splash terbentuk.
    await tester.pump();
    // Lewati Future.delayed(Duration(seconds: 2)) di SplashPage.
    await tester.pump(const Duration(seconds: 3));
    // Selesaikan semua animasi navigasi.
    await tester.pumpAndSettle();
  }

  /// Tap "Mulai" di MainMenuPage dan tunggu SignatureWorkspacePage tampil.
  Future<void> navigateToWorkspace(WidgetTester tester) async {
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
  }

  /// Polling helper — tunggu feedback save "Tersimpan" atau "Gagal" muncul.
  ///
  /// Menggunakan [tester.pump] satu detik per iterasi (bukan pumpAndSettle)
  /// agar timer auto-dismiss InlineStatusRegion (4 detik) tidak ikut difiring
  /// sebelum assertion sempat memeriksa teks feedback.
  Future<bool> waitForSaveFeedback(WidgetTester tester) async {
    for (int i = 0; i < 15; i++) {
      await tester.pump(const Duration(seconds: 1));
      final success = find.textContaining('Tersimpan').evaluate().isNotEmpty;
      final failure = find.textContaining('Gagal').evaluate().isNotEmpty;
      if (success || failure) return true;
    }
    return false;
  }

  /// Gambar satu stroke diagonal pada SignatureCanvas.
  ///
  /// Menggunakan [SignatureCanvas] sebagai target drag agar tidak mengenai
  /// GestureDetector dari Scaffold/AppBar (false positive).
  Future<void> drawStroke(WidgetTester tester) async {
    await tester.drag(find.byType(SignatureCanvas), const Offset(72, 24));
    await tester.pumpAndSettle();
  }

  // ── TASK-004: Full save flow JPG ─────────────────────────────────────────

  group('TASK-004 — Full save flow JPG', () {
    testWidgets(
      'Splash → Menu → Workspace → draw → Simpan JPG → success feedback',
      (tester) async {
        await launchAndWaitForMenu(tester);

        // Verifikasi di main menu.
        expect(find.text('Mulai'), findsOneWidget);

        await navigateToWorkspace(tester);

        // Verifikasi workspace tampil.
        expect(find.text('Tanda Tangan'), findsOneWidget);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);

        // Gambar stroke agar canvas dirty dan tombol Simpan aktif.
        await drawStroke(tester);

        // Placeholder tidak tampil setelah drawing.
        expect(find.text('Belum ada tanda tangan pada canvas'), findsNothing);

        // Buka save sheet.
        await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
        await tester.pumpAndSettle();
        expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

        // Isi nama file.
        await tester.enterText(
          find.byType(TextFormField),
          'ttd_integration_jpg',
        );
        await tester.pump();

        // JPG adalah pilihan default — tidak perlu mengubah radio.

        // Tap tombol Simpan (FilledButton) di dalam save sheet.
        // pumpAndSettle diperlukan agar sheet menutup dan state diperbaharui.
        await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
        await tester.pumpAndSettle();

        // Polling sampai feedback 'Tersimpan' muncul (max 15s).
        // Tidak menggunakan pumpAndSettle(15s) agar timer auto-dismiss
        // InlineStatusRegion (4s) tidak ikut terfired sebelum assertion.
        final feedbackFound = await waitForSaveFeedback(tester);
        expect(
          feedbackFound,
          isTrue,
          reason: 'Save feedback tidak muncul dalam 15 detik',
        );
        expect(find.textContaining('Tersimpan'), findsOneWidget);
        print('[TASK-004] JPG save flow: PASSED');
      },
    );
  });

  // ── TASK-005: Full save flow PNG ─────────────────────────────────────────

  group('TASK-005 — Full save flow PNG', () {
    testWidgets('Workspace → draw → Simpan PNG → success feedback', (
      tester,
    ) async {
      await launchAndWaitForMenu(tester);
      await navigateToWorkspace(tester);

      await drawStroke(tester);
      expect(find.text('Belum ada tanda tangan pada canvas'), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'ttd_integration_png');
      await tester.pump();

      // Pilih format PNG — label lengkap sesuai save_signature_sheet.dart.
      await tester.tap(find.text('PNG — latar transparan'));
      await tester.pumpAndSettle();

      // Tap submit button di sheet.
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      // Polling sampai feedback muncul.
      final feedbackFound = await waitForSaveFeedback(tester);
      expect(
        feedbackFound,
        isTrue,
        reason: 'Save feedback tidak muncul dalam 15 detik',
      );
      expect(find.textContaining('Tersimpan'), findsOneWidget);
      print('[TASK-005] PNG save flow: PASSED');
    });
  });

  // ── TASK-006: Clear canvas flow ───────────────────────────────────────────

  group('TASK-006 — Clear canvas flow', () {
    testWidgets(
      'draw stroke → tap Hapus → konfirmasi dialog → canvas kembali empty',
      (tester) async {
        await launchAndWaitForMenu(tester);
        await navigateToWorkspace(tester);

        // Gambar stroke.
        await drawStroke(tester);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsNothing);

        // Tap Hapus.
        await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
        await tester.pumpAndSettle();

        // AlertDialog konfirmasi muncul.
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Hapus tanda tangan?'), findsOneWidget);

        // Konfirmasi Hapus dari dialog.
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Hapus'),
          ),
        );
        await tester.pumpAndSettle();

        // Canvas kembali ke empty state.
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
        print('[TASK-006] Clear canvas flow: PASSED');
      },
    );

    testWidgets('tap Batal pada dialog konfirmasi → canvas tetap dirty', (
      tester,
    ) async {
      await launchAndWaitForMenu(tester);
      await navigateToWorkspace(tester);

      await drawStroke(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      // Pilih Batal — canvas tidak di-clear.
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Batal'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      // Placeholder masih tidak tampil (canvas masih dirty).
      expect(find.text('Belum ada tanda tangan pada canvas'), findsNothing);
      print('[TASK-006b] Cancel clear: PASSED');
    });
  });

  // ── TASK-008: Help & About sheets dari menu ───────────────────────────────

  group('TASK-008 — Help & About sheets dari menu', () {
    testWidgets(
      'HelpSheet dapat diakses dari menu, isi tampil, dapat ditutup',
      (tester) async {
        await launchAndWaitForMenu(tester);

        // Scroll ke tombol jika diperlukan (konten menu mungkin panjang).
        await tester.ensureVisible(find.text('Lihat Bantuan'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lihat Bantuan'));
        await tester.pumpAndSettle();

        // HelpSheet tampil dengan konten yang benar.
        // Note: _SupportCard di background juga ber-teks "Bantuan",
        // sehingga saat sheet terbuka ada ≥2 instance teks ini di tree.
        expect(find.text('Bantuan'), findsAtLeastNWidgets(2));
        expect(find.text('Cara memakai aplikasi'), findsOneWidget);

        // Tutup sheet.
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        // Sheet sudah tidak ada — konten unik HelpSheet hilang.
        // "Bantuan" tetap ada satu dari _SupportCard header.
        expect(find.text('Cara memakai aplikasi'), findsNothing);
        expect(find.text('Bantuan'), findsOneWidget);
        print('[TASK-008a] HelpSheet: PASSED');
      },
    );

    testWidgets(
      'AboutSheet dapat diakses dari menu, isi tampil, dapat ditutup',
      (tester) async {
        await launchAndWaitForMenu(tester);

        await tester.ensureVisible(find.text('Tentang Aplikasi'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tentang Aplikasi'));
        await tester.pumpAndSettle();

        // AboutSheet tampil dengan konten yang benar.
        expect(find.text('Tentang Aplikasi'), findsAtLeastNWidgets(1));
        expect(find.text('Tanda Tangan Digital'), findsAtLeastNWidgets(1));
        expect(find.text('v1.0.0'), findsOneWidget);

        // Tutup sheet.
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        expect(find.text('v1.0.0'), findsNothing);
        print('[TASK-008b] AboutSheet: PASSED');
      },
    );

    testWidgets('HelpSheet & About tidak mengubah workspace state', (
      tester,
    ) async {
      await launchAndWaitForMenu(tester);

      // Buka dan tutup HelpSheet.
      await tester.ensureVisible(find.text('Lihat Bantuan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat Bantuan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Buka dan tutup AboutSheet.
      await tester.ensureVisible(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tentang Aplikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // Masih di menu, tombol Mulai masih ada.
      expect(find.text('Mulai'), findsOneWidget);

      // Navigasi ke workspace berhasil.
      await navigateToWorkspace(tester);
      expect(find.text('Tanda Tangan'), findsOneWidget);
      expect(find.text('Belum ada tanda tangan pada canvas'), findsOneWidget);
      print('[TASK-008c] Sheets tidak mengubah workspace state: PASSED');
    });
  });
}
