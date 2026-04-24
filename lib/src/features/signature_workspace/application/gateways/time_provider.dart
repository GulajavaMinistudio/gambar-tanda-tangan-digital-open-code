/// Port (abstraksi) untuk mendapatkan waktu saat ini.
///
/// Memungkinkan injection waktu yang kontrolable sehingga [CollisionResolver]
/// dan unit test yang bergantung pada timestamp bisa berjalan deterministik.
abstract class TimeProvider {
  /// Mengembalikan [DateTime] saat ini.
  DateTime now();
}
