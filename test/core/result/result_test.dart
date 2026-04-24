import 'package:flutter_test/flutter_test.dart';
import 'package:ttd_digital/src/core/result/result_types.dart';

// ── Test doubles ─────────────────────────────────────────────────────────────

enum _TestFailure implements FailureReason { notFound, unauthorized }

// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('Success', () {
    test('dapat dibuat dengan data primitif', () {
      const result = Success(data: 42);
      expect(result.data, equals(42));
    });

    test('dapat dibuat dengan data String', () {
      const result = Success(data: 'tanda_tangan');
      expect(result.data, equals('tanda_tangan'));
    });

    test('equality: dua Success dengan data sama harus equal', () {
      const a = Success(data: 'sama');
      const b = Success(data: 'sama');
      expect(a, equals(b));
    });

    test('equality: dua Success dengan data berbeda tidak equal', () {
      const a = Success(data: 'a');
      const b = Success(data: 'b');
      expect(a, isNot(equals(b)));
    });

    test('props hanya berisi data', () {
      const result = Success(data: 99);
      expect(result.props, equals([99]));
    });
  });

  group('Failure', () {
    test('dapat dibuat dengan FailureReason', () {
      const result = Failure<int>(reason: _TestFailure.notFound);
      expect(result.reason, equals(_TestFailure.notFound));
    });

    test('equality: dua Failure dengan reason sama harus equal', () {
      const a = Failure<String>(reason: _TestFailure.unauthorized);
      const b = Failure<String>(reason: _TestFailure.unauthorized);
      expect(a, equals(b));
    });

    test('equality: dua Failure dengan reason berbeda tidak equal', () {
      const a = Failure<String>(reason: _TestFailure.notFound);
      const b = Failure<String>(reason: _TestFailure.unauthorized);
      expect(a, isNot(equals(b)));
    });

    test('props hanya berisi reason', () {
      const result = Failure<int>(reason: _TestFailure.notFound);
      expect(result.props, equals([_TestFailure.notFound]));
    });
  });

  group('Result pattern matching', () {
    test('switch pada Success mengembalikan data', () {
      const Result<int> result = Success(data: 7);

      final output = switch (result) {
        Success(:final data) => 'sukses: $data',
        Failure(:final reason) => 'gagal: $reason',
      };

      expect(output, equals('sukses: 7'));
    });

    test('switch pada Failure mengembalikan reason', () {
      const Result<int> result = Failure(reason: _TestFailure.notFound);

      final output = switch (result) {
        Success(:final data) => 'sukses: $data',
        Failure(:final reason) => 'gagal: $reason',
      };

      expect(output, equals('gagal: _TestFailure.notFound'));
    });

    test('is-check: Success is Result<T>', () {
      const Result<String> result = Success(data: 'ok');
      expect(result is Success<String>, isTrue);
      expect(result is Failure<String>, isFalse);
    });

    test('is-check: Failure is Result<T>', () {
      const Result<String> result = Failure(reason: _TestFailure.notFound);
      expect(result is Failure<String>, isTrue);
      expect(result is Success<String>, isFalse);
    });
  });

  group('Result — Equatable stringify', () {
    test('Success toString mengandung data', () {
      const result = Success(data: 'hello');
      expect(result.toString(), contains('hello'));
    });

    test('Failure toString mengandung reason', () {
      const result = Failure<int>(reason: _TestFailure.unauthorized);
      expect(result.toString(), contains('unauthorized'));
    });
  });
}
