import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ttd_digital/src/app/theme/app_color_scheme.dart';

void main() {
  group('AppColorScheme', () {
    group('light()', () {
      late ColorScheme scheme;

      setUp(() => scheme = AppColorScheme.light());

      test('returns ColorScheme dengan brightness.light', () {
        expect(scheme.brightness, Brightness.light);
      });

      test('primary sesuai primaryBrand #005232', () {
        expect(scheme.primary, const Color(0xFF005232));
      });

      test('secondary sesuai accentWarm #a43c12', () {
        expect(scheme.secondary, const Color(0xFFa43c12));
      });

      test('onPrimary adalah putih', () {
        expect(scheme.onPrimary, Colors.white);
      });

      test('onSecondary adalah putih', () {
        expect(scheme.onSecondary, Colors.white);
      });
    });

    group('dark()', () {
      late ColorScheme scheme;

      setUp(() => scheme = AppColorScheme.dark());

      test('returns ColorScheme dengan brightness.dark', () {
        expect(scheme.brightness, Brightness.dark);
      });

      test('secondary adalah lightened coral untuk dark mode', () {
        expect(scheme.secondary, const Color(0xFFFFAA80));
      });
    });

    group('AppColorSchemeX extension', () {
      test('textSecondary didelegasikan ke onSurfaceVariant', () {
        final scheme = AppColorScheme.light();
        expect(scheme.textSecondary, scheme.onSurfaceVariant);
      });

      test('outlineSubtle didelegasikan ke outlineVariant', () {
        final scheme = AppColorScheme.light();
        expect(scheme.outlineSubtle, scheme.outlineVariant);
      });

      test('surfaceBase didelegasikan ke surfaceContainerLowest', () {
        final scheme = AppColorScheme.light();
        expect(scheme.surfaceBase, scheme.surfaceContainerLowest);
      });

      test('extension juga bekerja pada dark scheme', () {
        final scheme = AppColorScheme.dark();
        expect(scheme.textSecondary, scheme.onSurfaceVariant);
        expect(scheme.outlineSubtle, scheme.outlineVariant);
        expect(scheme.surfaceBase, scheme.surfaceContainerLowest);
      });
    });
  });
}
