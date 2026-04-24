import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/export_format.dart';

void main() {
  group('ExportFormat.jpg', () {
    test('extension adalah .jpg', () {
      expect(ExportFormat.jpg.extension, equals('.jpg'));
    });

    test('mimeType adalah image/jpeg', () {
      expect(ExportFormat.jpg.mimeType, equals('image/jpeg'));
    });

    test('hasTransparentBackground adalah false (latar putih)', () {
      expect(ExportFormat.jpg.hasTransparentBackground, isFalse);
    });
  });

  group('ExportFormat.png', () {
    test('extension adalah .png', () {
      expect(ExportFormat.png.extension, equals('.png'));
    });

    test('mimeType adalah image/png', () {
      expect(ExportFormat.png.mimeType, equals('image/png'));
    });

    test('hasTransparentBackground adalah true (latar transparan)', () {
      expect(ExportFormat.png.hasTransparentBackground, isTrue);
    });
  });

  group('ExportFormat — kelengkapan enum', () {
    test('hanya terdiri dari 2 values: jpg dan png', () {
      expect(ExportFormat.values.length, equals(2));
    });

    test('seluruh values memiliki extension yang berbeda', () {
      final extensions = ExportFormat.values.map((f) => f.extension).toList();
      expect(extensions.toSet().length, equals(ExportFormat.values.length));
    });

    test('seluruh values memiliki mimeType yang berbeda', () {
      final mimeTypes = ExportFormat.values.map((f) => f.mimeType).toList();
      expect(mimeTypes.toSet().length, equals(ExportFormat.values.length));
    });

    test('jpg dan png memiliki hasTransparentBackground yang berlawanan', () {
      expect(
        ExportFormat.jpg.hasTransparentBackground,
        isNot(ExportFormat.png.hasTransparentBackground),
      );
    });
  });
}
