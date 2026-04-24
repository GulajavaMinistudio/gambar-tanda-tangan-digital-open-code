import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../features/signature_workspace/application/clear_canvas_use_case.dart';
import '../features/signature_workspace/application/save_signature_use_case.dart';
import '../features/signature_workspace/domain/collision_resolver.dart';
import '../features/signature_workspace/domain/file_name_validator.dart';
import '../features/signature_workspace/infrastructure/image_exporter_impl.dart';
import '../features/signature_workspace/infrastructure/media_storage_gateway_impl.dart';
import '../features/signature_workspace/infrastructure/media_store_channel.dart';
import '../features/signature_workspace/infrastructure/permission_gateway_impl.dart';
import '../features/signature_workspace/infrastructure/time_provider_impl.dart';

/// Merakit seluruh dependency layer untuk [SignatureWorkspacePage].
///
/// Menggunakan constructor injection manual — tanpa service locator library
/// eksternal (ALT-001). Bertindak sebagai composition root yang menyambungkan
/// domain → application → infrastructure → presentation.
///
/// Dependency yang tidak memerlukan build-time context diekspos sebagai
/// konstanta statis. Dependency yang memerlukan build-time context
/// ([repaintKey], [pixelRatio]) diterima sebagai parameter factory method.
class WorkspaceServiceLocator {
  const WorkspaceServiceLocator();

  // ── Context-independent singletons ────────────────────────────────────────

  /// Use case hapus canvas — domain pure, selalu mengembalikan [Success].
  static const ClearCanvasUseCase clearCanvasUseCase = ClearCanvasUseCase();

  static const MediaStorageGatewayImpl _mediaStorageGateway =
      MediaStorageGatewayImpl(channel: MediaStoreChannel());

  static const TimeProviderImpl _timeProvider = TimeProviderImpl();

  // ── Factory methods ────────────────────────────────────────────────────────

  /// Membangun [PermissionGatewayImpl] dengan closures ke `permission_handler`.
  ///
  /// Dibuat baru tiap pemanggilan karena berisi platform channel calls —
  /// tidak dapat di-cache sebagai const.
  PermissionGatewayImpl buildPermissionGateway() => PermissionGatewayImpl(
    getSdkInt: () async =>
        (await DeviceInfoPlugin().androidInfo).version.sdkInt,
    checkPermission: (ph.Permission permission) => permission.status,
    requestPermission: (ph.Permission permission) => permission.request(),
  );

  /// Merakit [SaveSignatureUseCase] lengkap dengan semua dependency-nya.
  ///
  /// Parameter [repaintKey] dan [pixelRatio] memerlukan build-time context
  /// dari [StatefulWidget] sehingga tidak dapat di-resolve pada assembly time.
  ///
  /// Dipanggil dari [_WorkspaceViewState._getOrCreateSaveUseCase] satu kali
  /// per lifecycle widget (lazy initialization).
  SaveSignatureUseCase buildSaveUseCase({
    required GlobalKey repaintKey,
    required double pixelRatio,
  }) => SaveSignatureUseCase(
    permissionGateway: buildPermissionGateway(),
    mediaStorageGateway: _mediaStorageGateway,
    timeProvider: _timeProvider,
    imageExporter: ImageExporterImpl(
      repaintBoundaryKey: repaintKey,
      pixelRatio: pixelRatio,
    ),
    fileNameValidator: const FileNameValidator(),
    collisionResolver: const CollisionResolver(),
  );
}
