import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/dtos/save_signature_request.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/export_format.dart';

void main() {
  group('SaveSignatureRequest', () {
    test('menyimpan field sesuai constructor', () {
      const request = SaveSignatureRequest(
        rawFileName: 'dokumen_ttd',
        exportFormat: ExportFormat.png,
      );

      expect(request.rawFileName, equals('dokumen_ttd'));
      expect(request.exportFormat, equals(ExportFormat.png));
    });

    test('equality bekerja untuk nilai yang sama', () {
      const first = SaveSignatureRequest(
        rawFileName: 'hasil_sign',
        exportFormat: ExportFormat.jpg,
      );
      const second = SaveSignatureRequest(
        rawFileName: 'hasil_sign',
        exportFormat: ExportFormat.jpg,
      );

      expect(first, equals(second));
    });

    test('props berisi rawFileName dan exportFormat', () {
      const request = SaveSignatureRequest(
        rawFileName: 'ttd_final',
        exportFormat: ExportFormat.png,
      );

      expect(request.props, equals(['ttd_final', ExportFormat.png]));
    });
  });
}
