/// Menangani collision nama file dengan menambahkan suffix timestamp.
///
/// Format suffix: `_yyyyMMdd_HHmmss` (REQ-CAN-011).
///
/// [DateTime] di-inject sebagai parameter untuk deterministic testing —
/// tidak memanggil [DateTime.now()] secara langsung (ASSUMPTION-001).
class CollisionResolver {
  const CollisionResolver();

  /// Mengembalikan `[baseName]_yyyyMMdd_HHmmss` berdasarkan [now].
  ///
  /// Contoh:
  /// ```dart
  /// resolver.resolve('TandaTangan', DateTime(2026, 3, 27, 9, 30, 15))
  /// // → 'TandaTangan_20260327_093015'
  /// ```
  String resolve(String baseName, DateTime now) {
    final date =
        '${now.year}'
        '${_twoDigit(now.month)}'
        '${_twoDigit(now.day)}';
    final time =
        '${_twoDigit(now.hour)}'
        '${_twoDigit(now.minute)}'
        '${_twoDigit(now.second)}';
    return '${baseName}_${date}_$time';
  }

  String _twoDigit(int n) => n.toString().padLeft(2, '0');
}
