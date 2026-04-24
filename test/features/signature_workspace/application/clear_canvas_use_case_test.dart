import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/core/result/result_types.dart';
import 'package:ttd_digital/src/features/signature_workspace/application/clear_canvas_use_case.dart';

void main() {
  group('ClearCanvasUseCase', () {
    late ClearCanvasUseCase useCase;

    setUp(() {
      useCase = const ClearCanvasUseCase();
    });

    test('execute selalu mengembalikan Success', () {
      final result = useCase.execute();

      expect(result, isA<Success<void>>());
    });

    test('execute tidak mengembalikan Failure', () {
      final result = useCase.execute();

      expect(result, isNot(isA<Failure<void>>()));
    });

    test('dapat dipanggil berulang kali dengan hasil konsisten', () {
      final first = useCase.execute();
      final second = useCase.execute();

      expect(first, isA<Success<void>>());
      expect(second, isA<Success<void>>());
      expect(first, equals(second));
    });
  });
}
