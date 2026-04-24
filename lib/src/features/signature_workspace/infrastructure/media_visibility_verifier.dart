import 'package:flutter/services.dart';

import 'media_store_channel.dart';

/// Verifier visibilitas file di gallery — digunakan untuk acceptance testing
/// (GUD-INF-002, TASK-016).
///
/// Melakukan polling ke [MediaStoreChannel.checkMediaVisibility] sampai file
/// terdeteksi di MediaStore atau [timeout] tercapai.
///
/// Timeout default: 10 detik (PRD §7.3, TASK-017). Jika timeout tercapai
/// tanpa visibility, [isVisible] mengembalikan `false`.
///
/// Contoh penggunaan produksi:
/// ```dart
/// final verifier = MediaVisibilityVerifier(
///   channel: MediaStoreChannel(),
/// );
/// final visible = await verifier.isVisible('tandatangan_20260331_120000.jpg');
/// ```
///
/// Contoh penggunaan test (mempercepat polling):
/// ```dart
/// final verifier = MediaVisibilityVerifier(
///   channel: mockChannel,
///   pollInterval: Duration.zero,
/// );
/// ```
class MediaVisibilityVerifier {
  const MediaVisibilityVerifier({
    required MediaStoreChannel channel,
    this.pollInterval = const Duration(milliseconds: 200),
  }) : _channel = channel;

  final MediaStoreChannel _channel;

  /// Interval antar polling ke MediaStore. Default 200ms.
  ///
  /// Diekspos sebagai field (bukan privat) agar dapat di-override di test
  /// tanpa perlu subclassing.
  final Duration pollInterval;

  /// Mengembalikan `true` jika file dengan [fileName] terlihat di MediaStore
  /// sebelum [timeout] tercapai; `false` jika timeout.
  ///
  /// [timeout] default 10 detik sesuai PRD §7.3. Jika timeout tercapai tanpa
  /// visibility, caller dapat memetakannya ke [SaveFailureReason.mediaIndexingTimeout].
  ///
  /// [PlatformException] saat polling di-swallow dan dianggap "belum terlihat"
  /// — polling tetap dilanjutkan sampai timeout.
  Future<bool> isVisible(
    String fileName, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final deadline = DateTime.now().add(timeout);

    while (DateTime.now().isBefore(deadline)) {
      try {
        if (await _channel.checkMediaVisibility(fileName)) {
          return true;
        }
      } on PlatformException {
        // Treat platform error sebagai "belum terlihat" — lanjutkan polling.
      }
      await Future<void>.delayed(pollInterval);
    }

    return false;
  }
}
