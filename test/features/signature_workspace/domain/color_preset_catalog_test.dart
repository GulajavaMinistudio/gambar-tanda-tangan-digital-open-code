import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/color_preset_catalog.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/stroke_color.dart';

void main() {
  group('ColorPresetCatalog', () {
    test('jumlah preset adalah 22', () {
      expect(ColorPresetCatalog.presets.length, equals(22));
    });

    test('defaultColor adalah Hitam dan berada di index 0', () {
      expect(
        ColorPresetCatalog.defaultColor,
        equals(const StrokeColor(name: 'Hitam', hexValue: 0xFF000000)),
      );
      expect(
        ColorPresetCatalog.presets.first,
        equals(ColorPresetCatalog.defaultColor),
      );
    });

    test('urutan nama dan hex value sesuai baseline', () {
      const expected = <({String name, int hexValue})>[
        (name: 'Hitam', hexValue: 0xFF000000),
        (name: 'Abu Muda', hexValue: 0xFFBDBDBD),
        (name: 'Merah', hexValue: 0xFFF44336),
        (name: 'Pink', hexValue: 0xFFE91E63),
        (name: 'Ungu Muda', hexValue: 0xFFBA68C8),
        (name: 'Ungu Tua', hexValue: 0xFF7B1FA2),
        (name: 'Indigo', hexValue: 0xFF3F51B5),
        (name: 'Biru Tua', hexValue: 0xFF1976D2),
        (name: 'Biru Muda', hexValue: 0xFF03A9F4),
        (name: 'Cyan', hexValue: 0xFF00BCD4),
        (name: 'Teal', hexValue: 0xFF009688),
        (name: 'Hijau Tua', hexValue: 0xFF388E3C),
        (name: 'Hijau Muda', hexValue: 0xFF8BC34A),
        (name: 'Hijau Lemon', hexValue: 0xFFCDDC39),
        (name: 'Kuning', hexValue: 0xFFFFEB3B),
        (name: 'Amber', hexValue: 0xFFFFC107),
        (name: 'Orange', hexValue: 0xFFFF9800),
        (name: 'Orange Tua', hexValue: 0xFFF57C00),
        (name: 'Coklat', hexValue: 0xFF795548),
        (name: 'Abu Gelap', hexValue: 0xFF616161),
        (name: 'Biru Abu Gelap', hexValue: 0xFF455A64),
        (name: 'Biru Abu Terang', hexValue: 0xFF90A4AE),
      ];

      const presets = ColorPresetCatalog.presets;
      for (var i = 0; i < expected.length; i++) {
        expect(presets[i].name, equals(expected[i].name));
        expect(presets[i].hexValue, equals(expected[i].hexValue));
      }
    });

    test('setiap nama warna unik', () {
      final names = ColorPresetCatalog.presets.map((e) => e.name).toList();
      expect(names.toSet().length, equals(names.length));
    });

    test('setiap hex value berada pada rentang ARGB 32-bit', () {
      for (final color in ColorPresetCatalog.presets) {
        expect(color.hexValue, inInclusiveRange(0x00000000, 0xFFFFFFFF));
      }
    });
  });
}
