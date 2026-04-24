// ignore_for_file: avoid_print

import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ttd_digital/main.dart' as app;
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_store_channel.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_visibility_verifier.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const mediaStoreChannel = MediaStoreChannel();
  const visibilityVerifier = MediaVisibilityVerifier(
    channel: mediaStoreChannel,
  );

  Future<int> currentSdkInt() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    return androidInfo.version.sdkInt;
  }

  String uniqueFileStem(String prefix) {
    return '${prefix}_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<String> waitForSaveTerminalMessage(
    WidgetTester tester, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final stopwatch = Stopwatch()..start();

    while (true) {
      final success = find.textContaining('Tersimpan');
      if (success.evaluate().isNotEmpty) {
        return 'success';
      }

      final failure = find.textContaining('Gagal');
      if (failure.evaluate().isNotEmpty) {
        return tester.widget<Text>(failure.first).data ?? 'Gagal';
      }

      if (stopwatch.elapsed > timeout) {
        final saveSheetVisible = find
            .text('Simpan Tanda Tangan')
            .evaluate()
            .isNotEmpty;
        final canvasVisible = find
            .byType(SignatureCanvas)
            .evaluate()
            .isNotEmpty;

        fail(
          'Timeout waiting for save result message. '
          'saveSheetVisible=$saveSheetVisible; '
          'canvasVisible=$canvasVisible',
        );
      }

      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<Duration> launchAndMeasureToMenu(WidgetTester tester) async {
    final stopwatch = Stopwatch()..start();
    app.main();
    await tester.pump();

    while (find.text('Mulai').evaluate().isEmpty) {
      if (stopwatch.elapsed > const Duration(seconds: 10)) {
        fail('Timeout waiting for MainMenuPage to appear.');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.pumpAndSettle();
    stopwatch.stop();
    return stopwatch.elapsed;
  }

  Future<void> navigateToWorkspace(WidgetTester tester) async {
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
  }

  Future<void> drawStroke(WidgetTester tester) async {
    await tester.drag(find.byType(SignatureCanvas), const Offset(72, 24));
    await tester.pumpAndSettle();
  }

  Future<String> saveAndMeasure(
    WidgetTester tester, {
    required String fileStem,
  }) async {
    final saveDurationStopwatch = Stopwatch()..start();

    await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

    final fileNameField = find.byType(TextFormField);
    await tester.tap(fileNameField);
    await tester.pumpAndSettle();
    final fileNameInput = tester.widget<TextFormField>(fileNameField);
    fileNameInput.controller!.text = fileStem;
    fileNameInput.controller!.selection = TextSelection.collapsed(
      offset: fileStem.length,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(fileNameInput.controller?.text, fileStem);
    await tester.pumpAndSettle();

    final sheetSaveButton = find.widgetWithText(FilledButton, 'Simpan');
    await tester.ensureVisible(sheetSaveButton);
    await tester.pumpAndSettle();

    final saveButton = tester.widget<FilledButton>(sheetSaveButton);
    expect(saveButton.onPressed, isNotNull);
    saveButton.onPressed!.call();
    await tester.pump();

    final terminalMessage = await waitForSaveTerminalMessage(tester);
    if (terminalMessage != 'success') {
      fail('Save flow ended in failure state: $terminalMessage');
    }

    await tester.pumpAndSettle();
    saveDurationStopwatch.stop();

    final expectedFileName = '$fileStem.jpg';
    expect(find.textContaining(expectedFileName), findsOneWidget);

    print(
      '[PHASE-7] save duration = ${saveDurationStopwatch.elapsedMilliseconds} ms',
    );

    expect(
      saveDurationStopwatch.elapsed,
      lessThanOrEqualTo(const Duration(seconds: 5)),
    );

    return expectedFileName;
  }

  Future<Duration> measureGalleryVisibility(String fileName) async {
    final stopwatch = Stopwatch()..start();
    final visible = await visibilityVerifier.isVisible(fileName);
    stopwatch.stop();

    expect(visible, isTrue);
    expect(stopwatch.elapsed, lessThanOrEqualTo(const Duration(seconds: 10)));
    return stopwatch.elapsed;
  }

  Future<FrameTimingSummarizer> measureCanvasSmoothness(
    WidgetTester tester,
  ) async {
    final timings = <FrameTiming>[];
    final canvasTopLeft = tester.getTopLeft(find.byType(SignatureCanvas));

    void timingsCallback(List<FrameTiming> newTimings) {
      timings.addAll(newTimings);
    }

    SchedulerBinding.instance.addTimingsCallback(timingsCallback);
    try {
      for (int i = 0; i < 60; i++) {
        final start =
            canvasTopLeft + Offset(24 + (i % 10) * 12, 24 + (i ~/ 10) * 24);
        final gesture = await tester.startGesture(start);
        await tester.pump(const Duration(milliseconds: 16));
        await gesture.moveBy(const Offset(24, 12));
        await tester.pump(const Duration(milliseconds: 16));
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 16));
      }

      await tester.pumpAndSettle();
    } finally {
      SchedulerBinding.instance.removeTimingsCallback(timingsCallback);
    }

    expect(timings, isNotEmpty);
    return FrameTimingSummarizer(timings);
  }

  group('Phase 7 — performance benchmarks', () {
    testWidgets('TASK-023 startup to main menu is under 3 seconds', (
      tester,
    ) async {
      final sdkInt = await currentSdkInt();
      final startupDuration = await launchAndMeasureToMenu(tester);

      binding.reportData ??= <String, dynamic>{};
      binding.reportData!['phase7_startup_ms'] = startupDuration.inMilliseconds;

      print(
        '[PHASE-7] startup on API $sdkInt = ${startupDuration.inMilliseconds} ms',
      );
      expect(startupDuration, lessThanOrEqualTo(const Duration(seconds: 3)));
    });

    testWidgets(
      'TASK-024 and TASK-025 save flow and gallery visibility stay within target',
      (tester) async {
        final sdkInt = await currentSdkInt();
        final fileStem = uniqueFileStem('perf_ui_jpg');

        await launchAndMeasureToMenu(tester);
        await navigateToWorkspace(tester);
        await drawStroke(tester);

        final fileName = await saveAndMeasure(tester, fileStem: fileStem);
        final visibilityDuration = await measureGalleryVisibility(fileName);

        binding.reportData ??= <String, dynamic>{};
        binding.reportData!['phase7_last_saved_file'] = fileName;
        binding.reportData!['phase7_gallery_visibility_ms'] =
            visibilityDuration.inMilliseconds;

        print(
          '[PHASE-7] gallery visibility on API $sdkInt = ${visibilityDuration.inMilliseconds} ms',
        );
      },
    );

    testWidgets('TASK-026 canvas drawing remains smooth for moderate strokes', (
      tester,
    ) async {
      await launchAndMeasureToMenu(tester);
      await navigateToWorkspace(tester);

      final summary = await measureCanvasSmoothness(tester);
      final summaryMap = summary.summary;
      binding.reportData ??= <String, dynamic>{};
      binding.reportData!['phase7_frame_summary'] = summaryMap;

      print('[PHASE-7] frame summary = $summaryMap');

      expect(
        summary.averageFrameBuildTime,
        lessThan(const Duration(milliseconds: 16)),
      );
      expect(
        summary.averageFrameRasterizerTime,
        lessThan(const Duration(milliseconds: 16)),
      );
      expect(
        summary.p90FrameBuildTime,
        lessThan(const Duration(milliseconds: 16)),
      );
      expect(
        summary.p90FrameRasterizerTime,
        lessThan(const Duration(milliseconds: 16)),
      );
    });
  });
}
