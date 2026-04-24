import 'package:flutter/services.dart';

/// Flutter-side wrapper untuk MethodChannel `ttd_digital/media_store`.
///
/// Menyediakan akses ke operasi MediaStore Android dari Dart dengan
/// parameter yang strongly-typed. Constructor-injectable untuk testability.
///
/// Kotlin side (`MediaStoreChannel.kt`) menangani branching API level
/// secara internal — Dart layer sepenuhnya agnostik terhadap API level Android.
class MediaStoreChannel {
  const MediaStoreChannel({MethodChannel? methodChannel})
    : _channel =
          methodChannel ?? const MethodChannel('ttd_digital/media_store');

  final MethodChannel _channel;

  /// Menyimpan image bytes ke Android storage.
  ///
  /// Kotlin side memilih antara MediaStore (API 29+) atau filesystem (API 21-28).
  ///
  /// Returns map: `{ 'finalFileName': String, 'resultUri': String }`.
  /// Throws [PlatformException] jika operasi gagal.
  Future<Map<String, String>> saveToMediaStore({
    required List<int> bytes,
    required String fileName,
    required String extension,
    required String mimeType,
  }) async {
    final raw = await _channel.invokeMapMethod<String, Object?>(
      'saveToMediaStore',
      {
        // Platform channel standard codec: List<int> → Uint8List → byte[] di Kotlin.
        'bytes': Uint8List.fromList(bytes),
        'fileName': fileName,
        'extension': extension,
        'mimeType': mimeType,
      },
    );
    return {
      'finalFileName':
          raw?['finalFileName'] as String? ?? '$fileName$extension',
      'resultUri': raw?['resultUri'] as String? ?? '',
    };
  }

  /// Mengecek apakah file dengan [fullName] sudah ada di storage.
  ///
  /// Kotlin side menggunakan MediaStore query (API 29+) atau file system check
  /// (API 21-28) secara transparan.
  ///
  /// Throws [PlatformException] jika terjadi error platform.
  Future<bool> fileExistsInMediaStore(String fullName) async {
    return await _channel.invokeMethod<bool>('fileExistsInMediaStore', {
          'fullName': fullName,
        }) ??
        false;
  }

  /// Mengecek visibilitas file di MediaStore — digunakan untuk acceptance
  /// testing (GUD-INF-002).
  ///
  /// Throws [PlatformException] jika terjadi error platform.
  Future<bool> checkMediaVisibility(String fullName) async {
    return await _channel.invokeMethod<bool>('checkMediaVisibility', {
          'fullName': fullName,
        }) ??
        false;
  }
}
