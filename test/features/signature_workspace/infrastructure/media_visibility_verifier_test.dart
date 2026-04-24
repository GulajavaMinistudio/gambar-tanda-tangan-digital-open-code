import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_store_channel.dart';
import 'package:ttd_digital/src/features/signature_workspace/infrastructure/media_visibility_verifier.dart';

class _MockMediaStoreChannel extends Mock implements MediaStoreChannel {}

/// Helper factory — buat [MediaVisibilityVerifier] dengan [pollInterval] nol
/// agar test tidak menunggu delay sungguhan.
MediaVisibilityVerifier _makeVerifier(_MockMediaStoreChannel channel) {
  return MediaVisibilityVerifier(channel: channel, pollInterval: Duration.zero);
}

void main() {
  late _MockMediaStoreChannel mockChannel;
  late MediaVisibilityVerifier verifier;

  setUp(() {
    mockChannel = _MockMediaStoreChannel();
    verifier = _makeVerifier(mockChannel);
  });

  group('MediaVisibilityVerifier — isVisible', () {
    test(
      'returns true saat file terlihat pada poll pertama (visible before timeout)',
      () async {
        when(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).thenAnswer((_) async => true);

        final result = await verifier.isVisible(
          'tandatangan.jpg',
          timeout: const Duration(seconds: 1),
        );

        expect(result, isTrue);
        // Cukup dipanggil sekali — tidak perlu poll lagi setelah true.
        verify(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).called(1);
      },
    );

    test(
      'returns true saat file terlihat setelah beberapa poll (visible mid-timeout)',
      () async {
        var callCount = 0;
        when(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).thenAnswer((_) async {
          callCount++;
          // Baru return true pada poll ke-3.
          return callCount >= 3;
        });

        final result = await verifier.isVisible(
          'tandatangan.jpg',
          timeout: const Duration(seconds: 1),
        );

        expect(result, isTrue);
        expect(callCount, greaterThanOrEqualTo(3));
      },
    );

    test(
      'returns false saat timeout tanpa file terlihat (timeout scenario)',
      () async {
        when(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).thenAnswer((_) async => false);

        final result = await verifier.isVisible(
          'tandatangan.jpg',
          // Timeout sangat kecil agar test tidak lambat.
          timeout: const Duration(milliseconds: 10),
        );

        expect(result, isFalse);
      },
    );

    test(
      'swallows PlatformException dan melanjutkan polling hingga timeout',
      () async {
        var callCount = 0;
        when(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).thenAnswer((_) async {
          callCount++;
          // Poll 1-2: lempar exception. Poll 3+: return false.
          if (callCount <= 2) {
            throw PlatformException(code: 'UNKNOWN_FAILURE');
          }
          return false;
        });

        final result = await verifier.isVisible(
          'tandatangan.jpg',
          timeout: const Duration(milliseconds: 10),
        );

        // Exception di-swallow — tidak throw ke caller. Result tetap false karena timeout.
        expect(result, isFalse);
      },
    );

    test(
      'returns true bahkan setelah PlatformException pada poll awal',
      () async {
        var callCount = 0;
        when(
          () => mockChannel.checkMediaVisibility('tandatangan.jpg'),
        ).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) throw PlatformException(code: 'UNKNOWN_FAILURE');
          // Poll ke-2: file sudah terlihat.
          return true;
        });

        final result = await verifier.isVisible(
          'tandatangan.jpg',
          timeout: const Duration(seconds: 1),
        );

        expect(result, isTrue);
        expect(callCount, equals(2));
      },
    );

    test('pollInterval default adalah 200ms (production config)', () {
      final defaultVerifier = MediaVisibilityVerifier(channel: mockChannel);

      expect(defaultVerifier.pollInterval, const Duration(milliseconds: 200));
    });
  });
}
