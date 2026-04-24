import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/features/signature_workspace/domain/file_name.dart';

void main() {
  group('FileName — trim whitespace', () {
    test('trim leading dan trailing whitespace', () {
      expect(FileName('  hello  ').value, equals('hello'));
    });

    test('trim tab dan newline', () {
      expect(FileName('\thello\n').value, equals('hello'));
    });

    test('trim whitespace di tengah TIDAK dihapus', () {
      expect(FileName('  tanda tangan  ').value, equals('tanda tangan'));
    });
  });

  group('FileName — sanitasi 9 karakter terlarang', () {
    test('backslash (\\) diganti _', () {
      expect(FileName(r'a\b').value, equals('a_b'));
    });

    test('forward slash (/) diganti _', () {
      expect(FileName('a/b').value, equals('a_b'));
    });

    test('colon (:) diganti _', () {
      expect(FileName('a:b').value, equals('a_b'));
    });

    test('asterisk (*) diganti _', () {
      expect(FileName('a*b').value, equals('a_b'));
    });

    test('question mark (?) diganti _', () {
      expect(FileName('a?b').value, equals('a_b'));
    });

    test('double quote (") diganti _', () {
      expect(FileName('a"b').value, equals('a_b'));
    });

    test('less than (<) diganti _', () {
      expect(FileName('a<b').value, equals('a_b'));
    });

    test('greater than (>) diganti _', () {
      expect(FileName('a>b').value, equals('a_b'));
    });

    test('pipe (|) diganti _', () {
      expect(FileName('a|b').value, equals('a_b'));
    });

    test('kombinasi Tanda:Tangan? → Tanda_Tangan_', () {
      expect(FileName('Tanda:Tangan?').value, equals('Tanda_Tangan_'));
    });
  });

  group('FileName — karakter valid dipertahankan', () {
    test('spasi di tengah tidak diubah', () {
      expect(
        FileName('Tanda Tangan Digital').value,
        equals('Tanda Tangan Digital'),
      );
    });

    test('underscore dan dash tidak diubah', () {
      expect(
        FileName('tanda-tangan_digital').value,
        equals('tanda-tangan_digital'),
      );
    });

    test('angka tidak diubah', () {
      expect(FileName('tanda123').value, equals('tanda123'));
    });

    test('titik (.) tidak diubah', () {
      expect(FileName('tanda.tangan').value, equals('tanda.tangan'));
    });
  });

  group('FileName — rejection nama kosong', () {
    test('string kosong melempar InvalidFileNameException', () {
      expect(() => FileName(''), throwsA(isA<InvalidFileNameException>()));
    });

    test('whitespace saja melempar InvalidFileNameException', () {
      expect(() => FileName('   '), throwsA(isA<InvalidFileNameException>()));
    });

    test('tab dan newline saja melempar InvalidFileNameException', () {
      expect(() => FileName('\t\n'), throwsA(isA<InvalidFileNameException>()));
    });
  });

  group('FileName — Equatable equality', () {
    test('dua FileName dengan value sama harus equal', () {
      expect(FileName('test'), equals(FileName('test')));
    });

    test('dua FileName dengan value berbeda tidak equal', () {
      expect(FileName('test'), isNot(equals(FileName('other'))));
    });

    test('input dengan whitespace berbeda tapi value sama adalah equal', () {
      expect(FileName('  test  '), equals(FileName('test')));
    });

    test('props hanya berisi value', () {
      expect(FileName('hello').props, equals(['hello']));
    });
  });
}
