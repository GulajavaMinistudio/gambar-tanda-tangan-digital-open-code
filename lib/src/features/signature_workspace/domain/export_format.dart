/// Format export untuk hasil tanda tangan.
///
/// - [jpg]: latar putih, tidak ada transparansi (REQ-CAN-006).
/// - [png]: latar transparan (REQ-CAN-007).
enum ExportFormat {
  jpg,
  png;

  /// Ekstensi file termasuk titik, misal `.jpg` atau `.png`.
  String get extension => switch (this) {
    ExportFormat.jpg => '.jpg',
    ExportFormat.png => '.png',
  };

  /// MIME type sesuai RFC 2045/RFC 2046.
  String get mimeType => switch (this) {
    ExportFormat.jpg => 'image/jpeg',
    ExportFormat.png => 'image/png',
  };

  /// JPG tidak mendukung transparansi (latar harus putih).
  /// PNG mendukung transparansi (latar transparan).
  bool get hasTransparentBackground => switch (this) {
    ExportFormat.jpg => false,
    ExportFormat.png => true,
  };
}
