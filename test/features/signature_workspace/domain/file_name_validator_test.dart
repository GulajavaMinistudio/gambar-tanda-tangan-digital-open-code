import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/core/result/result_types.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/file_name.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/file_name_validator.dart';

void main() {
  late FileNameValidator validator;

  setUp(() {
    validator = const FileNameValidator();
  });

  group('FileNameValidator — input tidak valid (→ Failure)', () {
    test('string kosong mengembalikan Failure(EmptyFileNameFailure)', () {
      final result = validator.validate('');
      expect(result, isA<Failure<FileName>>());
      expect((result as Failure<FileName>).reason, isA<EmptyFileNameFailure>());
    });

    test('whitespace saja mengembalikan Failure(EmptyFileNameFailure)', () {
      final result = validator.validate('  ');
      expect(result, isA<Failure<FileName>>());
      expect((result as Failure<FileName>).reason, isA<EmptyFileNameFailure>());
    });

    test('tab dan newline saja mengembalikan Failure', () {
      final result = validator.validate('\t\n');
      expect(result, isA<Failure<FileName>>());
      expect((result as Failure<FileName>).reason, isA<EmptyFileNameFailure>());
    });
  });

  group('FileNameValidator — input valid (→ Success)', () {
    test('nama biasa mengembalikan Success berisi FileName', () {
      final result = validator.validate('valid name');
      expect(result, isA<Success<FileName>>());
      expect((result as Success<FileName>).data.value, equals('valid name'));
    });

    test('nama dengan leading/trailing whitespace — Success setelah trim', () {
      final result = validator.validate('  test  ');
      expect(result, isA<Success<FileName>>());
      expect((result as Success<FileName>).data.value, equals('test'));
    });

    test('nama dengan karakter terlarang — Success setelah sanitasi', () {
      final result = validator.validate('Tanda:Tangan?');
      expect(result, isA<Success<FileName>>());
      expect((result as Success<FileName>).data.value, equals('Tanda_Tangan_'));
    });

    test('nama satu karakter valid — Success', () {
      final result = validator.validate('T');
      expect(result, isA<Success<FileName>>());
      expect((result as Success<FileName>).data.value, equals('T'));
    });
  });

  group('FileNameValidator — tidak melempar exception', () {
    test('input kosong tidak melempar exception (mengembalikan Failure)', () {
      expect(() => validator.validate(''), returnsNormally);
    });

    test('whitespace saja tidak melempar exception', () {
      expect(() => validator.validate('   '), returnsNormally);
    });
  });

  group('FileNameValidator — EmptyFileNameFailure equality', () {
    test('dua EmptyFileNameFailure adalah equal', () {
      expect(
        const EmptyFileNameFailure(),
        equals(const EmptyFileNameFailure()),
      );
    });
  });
}
