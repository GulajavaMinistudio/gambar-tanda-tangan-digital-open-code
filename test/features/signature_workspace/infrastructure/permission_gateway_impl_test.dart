import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/permission_gateway.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/permission_gateway_impl.dart';

/// Helper factory — membuat [PermissionGatewayImpl] dengan
/// injected closures agar tidak bergantung pada platform channel.
PermissionGatewayImpl _makeImpl({
  required int sdkInt,
  ph.PermissionStatus checkStatus = ph.PermissionStatus.granted,
  ph.PermissionStatus requestStatus = ph.PermissionStatus.granted,
}) {
  return PermissionGatewayImpl(
    getSdkInt: () async => sdkInt,
    checkPermission: (_) async => checkStatus,
    requestPermission: (_) async => requestStatus,
  );
}

void main() {
  group('PermissionGatewayImpl — checkSavePermission', () {
    test(
      'API 33 → returns granted (scoped storage, no broad permission needed)',
      () async {
        final impl = _makeImpl(
          sdkInt: 33,
          // Closure ini tidak boleh dipanggil — API 33 harus bypass permission.
          checkStatus: ph.PermissionStatus.denied,
        );
        expect(await impl.checkSavePermission(), PermissionStatus.granted);
      },
    );

    test(
      'API 29 → returns granted (scoped storage, no broad permission needed)',
      () async {
        final impl = _makeImpl(
          sdkInt: 29,
          checkStatus: ph.PermissionStatus.denied,
        );
        expect(await impl.checkSavePermission(), PermissionStatus.granted);
      },
    );

    test('API 27 + storage granted → returns granted', () async {
      final impl = _makeImpl(
        sdkInt: 27,
        checkStatus: ph.PermissionStatus.granted,
      );
      expect(await impl.checkSavePermission(), PermissionStatus.granted);
    });

    test('API 27 + storage denied → returns denied', () async {
      final impl = _makeImpl(
        sdkInt: 27,
        checkStatus: ph.PermissionStatus.denied,
      );
      expect(await impl.checkSavePermission(), PermissionStatus.denied);
    });

    test('API 27 + permanently denied → returns permanentlyDenied', () async {
      final impl = _makeImpl(
        sdkInt: 27,
        checkStatus: ph.PermissionStatus.permanentlyDenied,
      );
      expect(
        await impl.checkSavePermission(),
        PermissionStatus.permanentlyDenied,
      );
    });
  });

  group('PermissionGatewayImpl — requestSavePermission', () {
    test('API 33 → returns granted without requesting permission', () async {
      final impl = _makeImpl(
        sdkInt: 33,
        requestStatus: ph.PermissionStatus.denied,
      );
      expect(await impl.requestSavePermission(), PermissionStatus.granted);
    });

    test('API 29 → returns granted without requesting permission', () async {
      final impl = _makeImpl(
        sdkInt: 29,
        requestStatus: ph.PermissionStatus.denied,
      );
      expect(await impl.requestSavePermission(), PermissionStatus.granted);
    });

    test(
      'API 27 + permission granted after request → returns granted',
      () async {
        final impl = _makeImpl(
          sdkInt: 27,
          requestStatus: ph.PermissionStatus.granted,
        );
        expect(await impl.requestSavePermission(), PermissionStatus.granted);
      },
    );

    test('API 27 + permission denied after request → returns denied', () async {
      final impl = _makeImpl(
        sdkInt: 27,
        requestStatus: ph.PermissionStatus.denied,
      );
      expect(await impl.requestSavePermission(), PermissionStatus.denied);
    });

    test('API 27 + permanently denied → returns permanentlyDenied', () async {
      final impl = _makeImpl(
        sdkInt: 27,
        requestStatus: ph.PermissionStatus.permanentlyDenied,
      );
      expect(
        await impl.requestSavePermission(),
        PermissionStatus.permanentlyDenied,
      );
    });
  });
}
