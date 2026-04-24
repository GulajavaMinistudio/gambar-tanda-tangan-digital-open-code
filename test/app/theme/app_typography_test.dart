import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart';

import 'package:ttd_digital/src/app/theme/app_typography.dart';

const _googleFontsAssets = <String>[
  'google_fonts/Manrope-Regular.ttf',
  'google_fonts/Manrope-SemiBold.ttf',
  'google_fonts/Inter-Regular.ttf',
  'google_fonts/Inter-Medium.ttf',
  'google_fonts/Inter-SemiBold.ttf',
];

class _MockGoogleFontsAssetManifest implements AssetManifest {
  @override
  List<String> listAssets() => _googleFontsAssets;

  @override
  List<AssetMetadata>? getAssetVariants(String key) {
    if (!_googleFontsAssets.contains(key)) {
      return null;
    }

    return <AssetMetadata>[
      AssetMetadata(key: key, targetDevicePixelRatio: null, main: true),
    ];
  }
}

void main() {
  // google_fonts membutuhkan Flutter binding untuk mengakses rootBundle.
  // allowRuntimeFetching = false mencegah network call di test environment.
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    assetManifest = _MockGoogleFontsAssetManifest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
          if (message == null) {
            return null;
          }

          final assetKey = Uri.decodeFull(
            utf8.decode(
              message.buffer.asUint8List(
                message.offsetInBytes,
                message.lengthInBytes,
              ),
            ),
          );

          if (_googleFontsAssets.contains(assetKey)) {
            return ByteData.sublistView(Uint8List.fromList(<int>[0]));
          }

          return null;
        });
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDownAll(() {
    assetManifest = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', null);
  });

  group('AppTypography', () {
    late final textTheme = AppTypography.textTheme();

    // Helper: ekstrak font family dari TextStyle google_fonts.
    // google_fonts menyematkan nama font di properti fontFamily dengan format
    // 'packages/google_fonts/FontName', sehingga contains() dipakai.
    String? fontFamilyOf(String slot) {
      return switch (slot) {
        'displayLarge' => textTheme.displayLarge?.fontFamily,
        'displayMedium' => textTheme.displayMedium?.fontFamily,
        'displaySmall' => textTheme.displaySmall?.fontFamily,
        'headlineLarge' => textTheme.headlineLarge?.fontFamily,
        'headlineMedium' => textTheme.headlineMedium?.fontFamily,
        'headlineSmall' => textTheme.headlineSmall?.fontFamily,
        'titleLarge' => textTheme.titleLarge?.fontFamily,
        'titleMedium' => textTheme.titleMedium?.fontFamily,
        'titleSmall' => textTheme.titleSmall?.fontFamily,
        'bodyLarge' => textTheme.bodyLarge?.fontFamily,
        'bodyMedium' => textTheme.bodyMedium?.fontFamily,
        'bodySmall' => textTheme.bodySmall?.fontFamily,
        'labelLarge' => textTheme.labelLarge?.fontFamily,
        'labelMedium' => textTheme.labelMedium?.fontFamily,
        'labelSmall' => textTheme.labelSmall?.fontFamily,
        _ => null,
      };
    }

    group('textTheme() — tidak null', () {
      test('semua 15 slot TextTheme tidak null', () {
        expect(textTheme.displayLarge, isNotNull);
        expect(textTheme.displayMedium, isNotNull);
        expect(textTheme.displaySmall, isNotNull);
        expect(textTheme.headlineLarge, isNotNull);
        expect(textTheme.headlineMedium, isNotNull);
        expect(textTheme.headlineSmall, isNotNull);
        expect(textTheme.titleLarge, isNotNull);
        expect(textTheme.titleMedium, isNotNull);
        expect(textTheme.titleSmall, isNotNull);
        expect(textTheme.bodyLarge, isNotNull);
        expect(textTheme.bodyMedium, isNotNull);
        expect(textTheme.bodySmall, isNotNull);
        expect(textTheme.labelLarge, isNotNull);
        expect(textTheme.labelMedium, isNotNull);
        expect(textTheme.labelSmall, isNotNull);
      });
    });

    group('Display roles — Manrope', () {
      for (final slot in ['displayLarge', 'displayMedium', 'displaySmall']) {
        test('$slot menggunakan Manrope', () {
          expect(
            fontFamilyOf(slot)?.contains('Manrope'),
            isTrue,
            reason: '$slot harus memakai Manrope (Editorial voice)',
          );
        });
      }
    });

    group('Headline roles — Manrope', () {
      for (final slot in ['headlineLarge', 'headlineMedium', 'headlineSmall']) {
        test('$slot menggunakan Manrope', () {
          expect(
            fontFamilyOf(slot)?.contains('Manrope'),
            isTrue,
            reason: '$slot harus memakai Manrope (Editorial voice)',
          );
        });
      }
    });

    group('Title roles — Inter', () {
      for (final slot in ['titleLarge', 'titleMedium', 'titleSmall']) {
        test('$slot menggunakan Inter', () {
          expect(
            fontFamilyOf(slot)?.contains('Inter'),
            isTrue,
            reason: '$slot harus memakai Inter (Functional voice)',
          );
        });
      }
    });

    group('Body roles — Inter', () {
      for (final slot in ['bodyLarge', 'bodyMedium', 'bodySmall']) {
        test('$slot menggunakan Inter', () {
          expect(
            fontFamilyOf(slot)?.contains('Inter'),
            isTrue,
            reason: '$slot harus memakai Inter (Functional voice)',
          );
        });
      }
    });

    group('Label roles — Inter', () {
      for (final slot in ['labelLarge', 'labelMedium', 'labelSmall']) {
        test('$slot menggunakan Inter', () {
          expect(
            fontFamilyOf(slot)?.contains('Inter'),
            isTrue,
            reason: '$slot harus memakai Inter (Functional voice)',
          );
        });
      }
    });

    group('Spec role mapping — ukuran font kritis', () {
      // headlineSurface → headlineMedium (28sp, Manrope)
      test('headlineMedium (headlineSurface) fontSize = 28', () {
        expect(textTheme.headlineMedium?.fontSize, 28);
      });

      // titleSection → titleLarge (22sp, Inter)
      test('titleLarge (titleSection) fontSize = 22', () {
        expect(textTheme.titleLarge?.fontSize, 22);
      });

      // bodyPrimary → bodyLarge (16sp, Inter)
      test('bodyLarge (bodyPrimary) fontSize = 16', () {
        expect(textTheme.bodyLarge?.fontSize, 16);
      });

      // labelAction → labelLarge (14sp, Inter, w600)
      test('labelLarge (labelAction) fontSize = 14', () {
        expect(textTheme.labelLarge?.fontSize, 14);
      });

      // labelMeta → labelSmall (11sp, Inter)
      test('labelSmall (labelMeta) fontSize = 11', () {
        expect(textTheme.labelSmall?.fontSize, 11);
      });
    });
  });
}
