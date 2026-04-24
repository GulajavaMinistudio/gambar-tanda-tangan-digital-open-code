import 'stroke_color.dart';

/// Source of truth untuk daftar warna preset Color Picker (REQ-CAN-014).
class ColorPresetCatalog {
  const ColorPresetCatalog._();

  /// Warna default v1 adalah Hitam (index 0).
  static const StrokeColor defaultColor = StrokeColor(
    name: 'Hitam',
    hexValue: 0xFF000000,
  );

  /// 22 warna preset yang harus mempertahankan urutan baseline existing.
  static const List<StrokeColor> presets = [
    defaultColor,
    StrokeColor(name: 'Abu Muda', hexValue: 0xFFBDBDBD),
    StrokeColor(name: 'Merah', hexValue: 0xFFF44336),
    StrokeColor(name: 'Pink', hexValue: 0xFFE91E63),
    StrokeColor(name: 'Ungu Muda', hexValue: 0xFFBA68C8),
    StrokeColor(name: 'Ungu Tua', hexValue: 0xFF7B1FA2),
    StrokeColor(name: 'Indigo', hexValue: 0xFF3F51B5),
    StrokeColor(name: 'Biru Tua', hexValue: 0xFF1976D2),
    StrokeColor(name: 'Biru Muda', hexValue: 0xFF03A9F4),
    StrokeColor(name: 'Cyan', hexValue: 0xFF00BCD4),
    StrokeColor(name: 'Teal', hexValue: 0xFF009688),
    StrokeColor(name: 'Hijau Tua', hexValue: 0xFF388E3C),
    StrokeColor(name: 'Hijau Muda', hexValue: 0xFF8BC34A),
    StrokeColor(name: 'Hijau Lemon', hexValue: 0xFFCDDC39),
    StrokeColor(name: 'Kuning', hexValue: 0xFFFFEB3B),
    StrokeColor(name: 'Amber', hexValue: 0xFFFFC107),
    StrokeColor(name: 'Orange', hexValue: 0xFFFF9800),
    StrokeColor(name: 'Orange Tua', hexValue: 0xFFF57C00),
    StrokeColor(name: 'Coklat', hexValue: 0xFF795548),
    StrokeColor(name: 'Abu Gelap', hexValue: 0xFF616161),
    StrokeColor(name: 'Biru Abu Gelap', hexValue: 0xFF455A64),
    StrokeColor(name: 'Biru Abu Terang', hexValue: 0xFF90A4AE),
  ];
}
