import 'breakpoints.dart';

// Max content width per surface — sesuai spec-design-visual-direction §4.4
// Responsive Container Contract.
//
// | Surface               | Tablet max width | Note                              |
// |-----------------------|------------------|-----------------------------------|
// | Main Menu             | ~720dp           | hero + card tetap satu alur       |
// | Signature Workspace   | ~840dp           | canvas dominan, action row tetap  |
// | Save Sheet / Dialog   | ~560dp           | form vertikal sederhana           |
// | Help / About          | ~560dp           | sheet informasi sekunder          |
//
// Pada smartphone, konten selalu bentang penuh (tidak ada max width aktif).

/// Menyediakan max content width per surface berdasarkan [DeviceCategory].
///
/// Nilai ini dipakai oleh [ResponsiveContainer] untuk membatasi dan me-center
/// konten pada tablet portrait, sesuai REQ-VIS-008.
///
/// Cara pakai:
/// ```dart
/// final tokens = LayoutTokens.of(DeviceCategory.tablet);
/// Container(constraints: BoxConstraints(maxWidth: tokens.mainMenuMaxWidth))
/// ```
final class LayoutTokens {
  const LayoutTokens._({
    required this.mainMenuMaxWidth,
    required this.workspaceMaxWidth,
    required this.sheetMaxWidth,
  });

  /// Max width untuk Main Menu surface (spec: `~720dp`).
  final double mainMenuMaxWidth;

  /// Max width untuk Signature Workspace surface (spec: `~840dp`).
  final double workspaceMaxWidth;

  /// Max width untuk Save Sheet, Help, dan About surface (spec: `~560dp`).
  final double sheetMaxWidth;

  /// Token untuk [DeviceCategory.smartphone] — tidak ada pembatasan lebar,
  /// semua surface bentang penuh (`double.infinity`).
  static const LayoutTokens smartphone = LayoutTokens._(
    mainMenuMaxWidth: double.infinity,
    workspaceMaxWidth: double.infinity,
    sheetMaxWidth: double.infinity,
  );

  /// Token untuk [DeviceCategory.tablet] — max width terbatas dan di-center
  /// sesuai spec §4.4 Responsive Container Contract.
  static const LayoutTokens tablet = LayoutTokens._(
    mainMenuMaxWidth: 720,
    workspaceMaxWidth: 840,
    sheetMaxWidth: 560,
  );

  /// Mengembalikan [LayoutTokens] yang sesuai untuk [category].
  ///
  /// Shortcut agar widget tidak perlu switch secara manual.
  static LayoutTokens of(DeviceCategory category) {
    return switch (category) {
      DeviceCategory.smartphone => smartphone,
      DeviceCategory.tablet => tablet,
    };
  }
}
