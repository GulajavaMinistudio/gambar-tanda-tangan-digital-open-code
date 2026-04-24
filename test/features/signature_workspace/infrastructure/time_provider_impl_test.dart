import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/gateways/time_provider.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/time_provider_impl.dart';

void main() {
  group('TimeProviderImpl', () {
    late TimeProviderImpl sut;

    setUp(() {
      sut = const TimeProviderImpl();
    });

    test('implements TimeProvider interface', () {
      expect(sut, isA<TimeProvider>());
    });

    test('now() mengembalikan DateTime yang dekat dengan waktu sistem', () {
      final before = DateTime.now();
      final result = sut.now();
      final after = DateTime.now();

      // result harus berada dalam rentang [before, after]
      expect(
        result.isAfter(before.subtract(const Duration(milliseconds: 1))),
        isTrue,
      );
      expect(
        result.isBefore(after.add(const Duration(milliseconds: 1))),
        isTrue,
      );
    });

    test(
      'now() mengembalikan nilai yang berbeda saat dipanggil berurutan',
      () async {
        final first = sut.now();
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final second = sut.now();

        expect(second.isAfter(first), isTrue);
      },
    );

    test('now() mengembalikan waktu dalam UTC lokal (bukan UTC murni)', () {
      final result = sut.now();
      // DateTime.now() menggunakan local time zone — isUtc harus false
      expect(result.isUtc, isFalse);
    });
  });
}
