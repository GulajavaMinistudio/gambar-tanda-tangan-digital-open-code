import 'package:equatable/equatable.dart';

import 'failure_reason.dart';

/// Generic result type for use cases and domain operations.
///
/// Pattern match exhaustively:
/// ```dart
/// switch (result) {
///   case Success(:final data) => ...,
///   case Failure(:final reason) => ...,
/// }
/// ```
sealed class Result<T> extends Equatable {
  const Result();
}

/// Represents a successful operation carrying [data].
final class Success<T> extends Result<T> {
  const Success({required this.data});

  final T data;

  @override
  List<Object?> get props => [data];
}

/// Represents a failed operation carrying a [reason].
final class Failure<T> extends Result<T> {
  const Failure({required this.reason});

  final FailureReason reason;

  @override
  List<Object?> get props => [reason];
}
