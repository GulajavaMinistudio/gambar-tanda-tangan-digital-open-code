import 'package:flutter_test/flutter_test.dart';

import 'package:ttd_digital/src/app/responsive/breakpoints.dart';

void main() {
  group('DeviceCategory', () {
    test('enum memiliki 2 nilai: smartphone dan tablet', () {
      expect(DeviceCategory.values, hasLength(2));
      expect(
        DeviceCategory.values,
        containsAll([DeviceCategory.smartphone, DeviceCategory.tablet]),
      );
    });
  });

  group('resolveCategory()', () {
    // ── Smartphone boundary ────────────────────────────────────────────────

    test('width 0dp → smartphone', () {
      expect(resolveCategory(0), DeviceCategory.smartphone);
    });

    test('width 360dp (Android referensi) → smartphone', () {
      expect(resolveCategory(360), DeviceCategory.smartphone);
    });

    test('width 599dp (tepat sebelum breakpoint) → smartphone', () {
      expect(resolveCategory(599), DeviceCategory.smartphone);
    });

    test('width 599.9dp (batas float sebelum 600) → smartphone', () {
      expect(resolveCategory(599.9), DeviceCategory.smartphone);
    });

    // ── Tablet boundary ───────────────────────────────────────────────────

    test('width 600dp (tepat di breakpoint) → tablet', () {
      expect(resolveCategory(600), DeviceCategory.tablet);
    });

    test('width 600.1dp (batas float setelah 600) → tablet', () {
      expect(resolveCategory(600.1), DeviceCategory.tablet);
    });

    test('width 720dp (tablet sedang) → tablet', () {
      expect(resolveCategory(720), DeviceCategory.tablet);
    });

    test('width 1024dp (tablet besar/landscape) → tablet', () {
      expect(resolveCategory(1024), DeviceCategory.tablet);
    });
  });
}
