import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart';

import 'package:ttd_digital/src/app/theme/app_theme.dart';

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
  // google_fonts membutuhkan Flutter binding; allowRuntimeFetching = false
  // mencegah network call di test environment.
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

  // ── Shared assertion helpers ─────────────────────────────────────────────

  void expectUseMaterial3(ThemeData theme) {
    expect(
      theme.useMaterial3,
      isTrue,
      reason: 'REQ-001: useMaterial3 harus true',
    );
  }

  void expectManrope(TextStyle? style, String slot) {
    expect(
      style?.fontFamily,
      contains('Manrope'),
      reason: '$slot harus menggunakan font Manrope (Editorial voice)',
    );
  }

  void expectInter(TextStyle? style, String slot) {
    expect(
      style?.fontFamily,
      contains('Inter'),
      reason: '$slot harus menggunakan font Inter (Functional voice)',
    );
  }

  // ── AppTheme.light() ─────────────────────────────────────────────────────

  group('AppTheme.light()', () {
    late final ThemeData theme = AppTheme.light();

    test('mengembalikan ThemeData non-null', () {
      expect(theme, isNotNull);
    });

    test('REQ-001: useMaterial3 aktif', () {
      expectUseMaterial3(theme);
    });

    test('colorScheme.brightness adalah Brightness.light', () {
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('REQ-002: colorScheme.primary sesuai primaryBrand #005232', () {
      expect(theme.colorScheme.primary, const Color(0xFF005232));
    });

    test('REQ-002: colorScheme.secondary sesuai accentWarm #a43c12', () {
      expect(theme.colorScheme.secondary, const Color(0xFFa43c12));
    });

    group('textTheme — fontFamily', () {
      test('displayLarge menggunakan Manrope', () {
        expectManrope(theme.textTheme.displayLarge, 'displayLarge');
      });

      test('headlineMedium (spec: headlineSurface) menggunakan Manrope', () {
        expectManrope(theme.textTheme.headlineMedium, 'headlineMedium');
      });

      test('bodyLarge (spec: bodyPrimary) menggunakan Inter', () {
        expectInter(theme.textTheme.bodyLarge, 'bodyLarge');
      });

      test('labelLarge (spec: labelAction) menggunakan Inter', () {
        expectInter(theme.textTheme.labelLarge, 'labelLarge');
      });

      test('titleLarge (spec: titleSection) menggunakan Inter', () {
        expectInter(theme.textTheme.titleLarge, 'titleLarge');
      });
    });
  });

  // ── AppTheme.dark() ──────────────────────────────────────────────────────

  group('AppTheme.dark()', () {
    late final ThemeData theme = AppTheme.dark();

    test('mengembalikan ThemeData non-null', () {
      expect(theme, isNotNull);
    });

    test('REQ-001: useMaterial3 aktif', () {
      expectUseMaterial3(theme);
    });

    test('colorScheme.brightness adalah Brightness.dark', () {
      expect(theme.colorScheme.brightness, Brightness.dark);
    });

    group('textTheme — fontFamily', () {
      test('headlineMedium menggunakan Manrope', () {
        expectManrope(theme.textTheme.headlineMedium, 'headlineMedium');
      });

      test('bodyLarge menggunakan Inter', () {
        expectInter(theme.textTheme.bodyLarge, 'bodyLarge');
      });
    });
  });

  // ── AppTheme light vs dark — sanity check ────────────────────────────────

  group('AppTheme light vs dark', () {
    test('light dan dark mengembalikan instance berbeda', () {
      expect(AppTheme.light(), isNot(same(AppTheme.dark())));
    });

    test('brightness light berbeda dari brightness dark', () {
      expect(
        AppTheme.light().colorScheme.brightness,
        isNot(AppTheme.dark().colorScheme.brightness),
      );
    });
  });
}
