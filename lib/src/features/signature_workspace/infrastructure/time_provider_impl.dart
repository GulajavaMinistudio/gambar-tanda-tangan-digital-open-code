import '../application/gateways/time_provider.dart';

/// Implementasi konkret [TimeProvider] yang mengembalikan [DateTime.now()].
///
/// Class ini sengaja sederhana — tujuannya adalah menjaga [SaveSignatureUseCase]
/// tetap testable dengan cara menginjeksikan implementasi palsu (fake) di test,
/// sementara produksi menggunakan jam sistem yang sesungguhnya (DIP, SRP).
///
/// Contoh penggunaan produksi:
/// ```dart
/// final useCase = SaveSignatureUseCase(
///   timeProvider: TimeProviderImpl(),
///   // ... gateway lainnya
/// );
/// ```
class TimeProviderImpl implements TimeProvider {
  const TimeProviderImpl();

  @override
  DateTime now() => DateTime.now();
}
