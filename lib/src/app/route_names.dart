/// Named route path constants for TTDigital.
///
/// Seluruh navigasi harus menggunakan konstanta ini via
/// [Navigator.pushNamed] atau [Navigator.pushReplacementNamed].
/// Dilarang menggunakan raw string literal untuk route paths.
abstract final class AppRoutes {
  /// Splash screen — initial entry surface.
  static const String splash = '/splash';

  /// Main menu — hub navigasi utama.
  static const String menu = '/menu';

  /// Signature workspace — canvas untuk membuat tanda tangan.
  static const String workspace = '/workspace';
}
