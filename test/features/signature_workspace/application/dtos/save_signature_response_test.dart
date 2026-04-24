import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/dtos/save_signature_response.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/export_format.dart';

void main() {
  group('SaveSignatureResponse', () {
    test('menyimpan field sesuai constructor', () {
      const response = SaveSignatureResponse(
        finalFileName: 'dokumen_ttd_20260330.png',
        outputFormat: ExportFormat.png,
        resultUri: 'content://media/external/images/media/42',
      );

      expect(response.finalFileName, equals('dokumen_ttd_20260330.png'));
      expect(response.outputFormat, equals(ExportFormat.png));
      expect(
        response.resultUri,
        equals('content://media/external/images/media/42'),
      );
    });

    test('equality bekerja untuk nilai yang sama', () {
      const first = SaveSignatureResponse(
        finalFileName: 'hasil_ttd.jpg',
        outputFormat: ExportFormat.jpg,
        resultUri: 'content://media/external/images/media/77',
      );
      const second = SaveSignatureResponse(
        finalFileName: 'hasil_ttd.jpg',
        outputFormat: ExportFormat.jpg,
        resultUri: 'content://media/external/images/media/77',
      );

      expect(first, equals(second));
    });

    test('props berisi finalFileName, outputFormat, dan resultUri', () {
      const response = SaveSignatureResponse(
        finalFileName: 'ttd_final.png',
        outputFormat: ExportFormat.png,
        resultUri: 'content://media/external/images/media/99',
      );

      expect(
        response.props,
        equals([
          'ttd_final.png',
          ExportFormat.png,
          'content://media/external/images/media/99',
        ]),
      );
    });
  });
}
