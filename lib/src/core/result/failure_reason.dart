/// Base interface for all domain failure reasons.
///
/// Subclasses are classes (extend Equatable) or enums (implement this).
/// Enums have value equality by default; classes must declare [props].
abstract class FailureReason {
  const FailureReason();
}
