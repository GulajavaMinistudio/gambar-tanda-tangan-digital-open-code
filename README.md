# TTDigital — Tanda Tangan Digital Flutter

Aplikasi utilitas offline untuk membuat gambar tanda tangan digital secara
langsung di perangkat Android melalui sentuhan jari di layar, lalu menyimpannya
ke koleksi gambar publik perangkat dalam format **JPG** atau **PNG**.

> Migrasi dari Android native (Kotlin) ke **Flutter Android** dengan target
> parity fitur penuh dan perbaikan UX, maintainability, serta kompatibilitas
> Android modern.

## Fitur Utama

- **Signature Canvas** — Area sentuh untuk menggambar tanda tangan dengan
  respons natural dan lancar
- **Color Picker** — Pilihan warna tinta dari preset warna yang tersedia
- **Export JPG** — Simpan hasil dengan latar putih
- **Export PNG** — Simpan hasil dengan latar transparan
- **Save Dialog** — Input nama file dengan validasi, pilihan format output
- **Device Storage** — Hasil tersimpan di koleksi gambar publik perangkat,
  dapat diakses dari aplikasi galeri
- **Permission Handling** — Flow izin akses media yang jelas dengan feedback
  untuk setiap skenario (granted, denied, permanently denied)
- **Offline-First** — Seluruh fitur berjalan tanpa koneksi internet
- **Help & About** — Panduan penggunaan dan informasi versi aplikasi

## Tech Stack

| Kategori         | Teknologi                                        |
| ---------------- | ------------------------------------------------ |
| Framework        | Flutter (Dart SDK ^3.11.3)                       |
| State Management | BLoC Cubit (`flutter_bloc`)                      |
| Architecture     | 4-Layer Clean Architecture                       |
| UI               | Material 3, `flutter_screenutil`, `google_fonts` |
| DI               | Constructor Injection manual (tanpa `get_it`)    |
| Navigation       | Named Routes (`Navigator.pushNamed`)             |
| Testing          | `flutter_test`, `bloc_test`                      |

## Arsitektur

Project menggunakan **4-layer Clean Architecture** per feature module:

```text
lib/src/features/<feature>/
├── presentation/   # Widgets, pages, Cubits
├── application/    # Use cases, DTOs
├── domain/         # Entities, value objects, business rules
└── infrastructure/ # Android adapters, platform integration
```

**Dependency rule**: source code dependencies hanya mengarah ke dalam
(presentation → application → domain ← infrastructure).

## Struktur Project

```text
lib/
├── main.dart                 # Entry point
└── src/
    ├── app/                  # Theme, routing, responsive
    └── features/             # Feature modules
        ├── splash/
        ├── main_menu/
        ├── signature_workspace/
        ├── help/
        └── about/
spec/                         # 8 technical specification documents
plan/                         # 13 implementation plans (291 tasks)
docs/                         # Technical guides & workflow documents
    └── mockups/              # 9 approved UI mockups (HTML)
test/                         # Unit, widget & integration tests
```

## Prerequisites

- **Flutter SDK** ^3.11.3
- **Android SDK** dengan minimal API level sesuai konfigurasi project
- **Android Emulator** atau perangkat fisik untuk development

## Getting Started

```bash
# 1. Clone repository
git clone <repository-url>
cd tanda_tangan_digital_flutter

# 2. Install dependencies
flutter pub get

# 3. Verifikasi environment
flutter doctor

# 4. Jalankan aplikasi
flutter run
```

## Development Commands

```bash
# Code quality
dart format .
dart analyze

# Run tests
flutter test --reporter=expanded

# Build APK
flutter build apk --release
```

## Status SDLC

| Fase          | Status                            | Artefak                                       |
| ------------- | --------------------------------- | --------------------------------------------- |
| PRD           | ✅ Selesai                         | `docs/prd-draft-migrasi-kotlin-ke-flutter.md` |
| Specification | ✅ Selesai (8 dokumen)             | `spec/`                                       |
| Mockup Design | ✅ Approved v3.0                   | `docs/mockups/` (9 surface)                   |
| Planning      | ✅ Selesai (13 dokumen, 291 tasks) | `plan/`                                       |
| **Coding**    | **⬜ Belum Dimulai**               | —                                             |
| Testing       | ⬜ Belum Dimulai                   | —                                             |
| Documentation | ⬜ Belum Dimulai                   | —                                             |

## Dokumentasi

- [Specification Overview](docs/SPECIFICATION_OVERVIEW.md) — Overview 8 specs,
  dependency map, key design decisions
- [Architecture Patterns](docs/ARCHITECTURE_PATTERNS.md) — Clean Architecture,
  Cubit pattern, canvas/export pipeline
- [Development Workflow](docs/DEVELOPMENT_WORKFLOW.md) — Git workflow, commit
  standards, code quality
- [Execution Workflow](docs/EXECUTION_WORKFLOW.md) — Phased execution strategy,
  13-plan sequential order
- [Testing Guide](docs/TESTING_GUIDE.md) — Testing per layer, coverage targets
- [UI/UX Guide](docs/UI_UX_GUIDE.md) — Material 3, responsive, theming,
  accessibility

## Lisensi

BSD 3-Clause License — lihat [LICENSE.md](LICENSE.md) untuk detail.
