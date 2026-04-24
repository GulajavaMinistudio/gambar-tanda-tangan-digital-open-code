// ignore_for_file: avoid_print

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:ttd_digital/main.dart' as app;
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/gateways.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_store_channel.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_visibility_verifier.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/permission_gateway_impl.dart';
import 'package:ttd_digital/src/features/signature_workspace/presentation/widgets/signature_canvas.dart';

const List<int> _tinyPngBytes = <int>[
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  13,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  248,
  255,
  159,
  161,
  30,
  0,
  7,
  130,
  2,
  127,
  63,
  160,
  93,
  155,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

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

  Future<void> launchAndWaitForMenu(WidgetTester tester) async {
    app.main();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Future<void> navigateToWorkspace(WidgetTester tester) async {
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
  }

  Future<void> drawStroke(WidgetTester tester) async {
    await tester.drag(find.byType(SignatureCanvas), const Offset(72, 24));
    await tester.pumpAndSettle();
  }

  PermissionGatewayImpl buildRuntimePermissionGateway() {
    return PermissionGatewayImpl(
      getSdkInt: currentSdkInt,
      checkPermission: (permission) => permission.status,
      requestPermission: (permission) => permission.request(),
    );
  }

  Future<void> waitForSaveFeedback(WidgetTester tester) async {
    for (int i = 0; i < 15; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final successVisible = find
          .textContaining('Tersimpan')
          .evaluate()
          .isNotEmpty;
      final failureVisible = find.textContaining('Gagal').evaluate().isNotEmpty;
      if (successVisible || failureVisible) {
        return;
      }
    }
  }

  group('Phase 6 — branch contract verification', () {
    testWidgets('current API branch returns expected storage URI contract', (
      tester,
    ) async {
      final sdkInt = await currentSdkInt();
      final baseName = uniqueFileStem('matrix_direct');

      final result = await mediaStoreChannel.saveToMediaStore(
        bytes: _tinyPngBytes,
        fileName: baseName,
        extension: '.png',
        mimeType: 'image/png',
      );

      final finalFileName = result['finalFileName']!;
      final resultUri = result['resultUri']!;

      if (sdkInt >= 29) {
        expect(resultUri, startsWith('content://'));
      } else {
        expect(resultUri, startsWith('file://'));
        expect(resultUri, contains('Pictures'));
        expect(resultUri, contains('TTD_Digital'));
      }

      final visible = await visibilityVerifier.isVisible(finalFileName);
      expect(visible, isTrue);

      print('[PHASE-6] direct branch contract ok on API $sdkInt -> $resultUri');
    });

    testWidgets('current API branch permission strategy matches runtime rules', (
      tester,
    ) async {
      final sdkInt = await currentSdkInt();
      final gateway = buildRuntimePermissionGateway();

      final checkStatus = await gateway.checkSavePermission();

      if (sdkInt >= 29) {
        expect(checkStatus, PermissionStatus.granted);
        final requestStatus = await gateway.requestSavePermission();
        expect(requestStatus, PermissionStatus.granted);
      } else {
        expect(
          checkStatus,
          anyOf(
            PermissionStatus.granted,
            PermissionStatus.denied,
            PermissionStatus.permanentlyDenied,
          ),
        );
      }

      print(
        '[PHASE-6] permission strategy observed on API $sdkInt -> $checkStatus',
      );
    });
  });

  group('Phase 6 — full save flow on current device branch', () {
    testWidgets('UI save flow writes visible JPG on current Android branch', (
      tester,
    ) async {
      final sdkInt = await currentSdkInt();
      final fileStem = uniqueFileStem('matrix_ui_jpg');
      final expectedFileName = '$fileStem.jpg';

      await launchAndWaitForMenu(tester);
      await navigateToWorkspace(tester);

      expect(find.text('Tanda Tangan'), findsOneWidget);
      await drawStroke(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Tanda Tangan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), fileStem);
      await tester.pump();

      await tester.tap(find.text('Simpan').last);
      await waitForSaveFeedback(tester);

      expect(find.textContaining('Tersimpan'), findsOneWidget);
      expect(find.textContaining(expectedFileName), findsOneWidget);

      final visible = await visibilityVerifier.isVisible(expectedFileName);
      expect(visible, isTrue);

      print(
        '[PHASE-6] UI save flow ok on API $sdkInt -> $expectedFileName visible',
      );
    });
  });
}
