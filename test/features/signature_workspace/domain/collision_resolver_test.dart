import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/collision_resolver.dart';

void main() {
  late CollisionResolver resolver;

  setUp(() {
    resolver = const CollisionResolver();
  });

  group('CollisionResolver — format suffix _yyyyMMdd_HHmmss', () {
    test('format dasar: baseName_20260327_093015', () {
      final now = DateTime(2026, 3, 27, 9, 30, 15);
      expect(
        resolver.resolve('TandaTangan', now),
        equals('TandaTangan_20260327_093015'),
      );
    });

    test('padding dua digit: bulan, hari, jam, menit, detik satu digit', () {
      final now = DateTime(2026, 1, 5, 8, 5, 3);
      expect(resolver.resolve('Tanda', now), equals('Tanda_20260105_080503'));
    });

    test('tengah malam 00:00:00 di-pad dengan benar', () {
      final now = DateTime(2026, 12, 31, 0, 0, 0);
      expect(resolver.resolve('Test', now), equals('Test_20261231_000000'));
    });

    test('waktu maksimum 23:59:59 di-format dengan benar', () {
      final now = DateTime(2026, 6, 15, 23, 59, 59);
      expect(resolver.resolve('Tanda', now), equals('Tanda_20260615_235959'));
    });

    test('baseName dengan underscore tidak mempengaruhi format', () {
      final now = DateTime(2026, 3, 27, 9, 30, 15);
      expect(
        resolver.resolve('tanda_tangan', now),
        equals('tanda_tangan_20260327_093015'),
      );
    });

    test('baseName dengan spasi tidak mempengaruhi format', () {
      final now = DateTime(2026, 3, 27, 9, 30, 15);
      expect(
        resolver.resolve('Tanda Tangan', now),
        equals('Tanda Tangan_20260327_093015'),
      );
    });
  });

  group('CollisionResolver — deterministic (DateTime di-inject)', () {
    test('dua resolve dengan DateTime sama menghasilkan string identik', () {
      final now = DateTime(2026, 3, 27, 9, 30, 15);
      expect(
        resolver.resolve('file', now),
        equals(resolver.resolve('file', now)),
      );
    });

    test('dua resolve dengan DateTime berbeda menghasilkan string berbeda', () {
      final now1 = DateTime(2026, 3, 27, 9, 30, 15);
      final now2 = DateTime(2026, 3, 27, 9, 30, 16);
      expect(
        resolver.resolve('file', now1),
        isNot(equals(resolver.resolve('file', now2))),
      );
    });
  });
}
