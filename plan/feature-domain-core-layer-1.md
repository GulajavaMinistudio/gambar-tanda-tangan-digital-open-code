---
goal: Implementasi domain layer — value objects, business rules, dan core types tanpa dependency ke Flutter
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-30
owner: Implementation Architect
status: Completed
tags:
  - feature
  - domain
  - clean-architecture
  - value-objects
  - business-rules
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi untuk domain layer aplikasi.
Domain layer adalah lapisan paling dalam pada Clean Architecture dan **tidak
boleh bergantung pada Flutter, Android API, plugin platform, atau detail
penyimpanan** (CON-ARC-001).

Seluruh business rules inti — sanitasi nama file, catalog warna preset,
format export, dan result types — didefinisikan di sini agar dapat diuji
secara terisolasi di dalam memori tanpa framework.

## 1. Requirements & Constraints

- **REQ-001**: Domain tidak boleh bergantung pada Flutter UI, Android native
  API, plugin, atau detail storage (CON-ARC-001).
- **REQ-002**: Jumlah dan urutan warna preset harus mengikuti baseline existing
  `Konstans.INT_KODE_WARNA` — 22 warna (REQ-CAN-014).
- **REQ-003**: Nama file harus di-trim, karakter terlarang dinormalisasi ke
  `_`, nama kosong setelah normalisasi harus gagal validasi
  (REQ-CAN-008, REQ-CAN-009, REQ-CAN-010).
- **REQ-004**: Collision handling harus menambahkan suffix
  `_yyyyMMdd_HHmmss` (REQ-CAN-011).
- **REQ-005**: JPG harus berlatar putih, PNG harus transparan
  (REQ-CAN-006, REQ-CAN-007).
- **REQ-006**: Warna baru hanya berlaku untuk stroke berikutnya dan tidak
  mengubah stroke yang sudah ada (CON-CAN-001).
- **SEC-001**: Nama file harus disanitasi untuk mencegah path traversal attack.
- **CON-001**: Domain hanya menggunakan Dart core library — tidak ada import
  `package:flutter/`.
- **CON-002**: v1 tidak menyediakan undo atau redo (REQ-CAN-005).
- **GUD-001**: Gunakan `equatable` untuk value object equality.
- **PAT-001**: Gunakan sealed class atau enum untuk result types dan failure
  reasons.

### Catatan Deviasi dari Spec

- **NOTE-SPEC-001**: `FileNameSanitizer` pada `spec-architecture` §4.3
  didaftarkan sebagai gateway interface. Plan ini **sengaja** mengimplementasi
  logika sanitasi nama file sebagai domain value objects (`FileName`,
  `FileNameValidator`, `CollisionResolver`) karena merupakan pure business
  rules tanpa dependency eksternal. Lihat ALT-002 untuk rasionalnya.
- **NOTE-SPEC-002**: `SaveFailureReason` memperluas taksonomi error
  `spec-infrastructure` §4.4 dari 7 menjadi 9 nilai — menambahkan
  `emptyFileName` dan `emptyCanvas` untuk kegagalan validasi bisnis yang
  terjadi sebelum interaksi platform.

## 2. Implementation Steps

### Implementation Phase 1 — Core Result Types

- GOAL-001: Membuat generic result types yang akan digunakan seluruh layer
  untuk menghindari passing null atau throwing exceptions secara tidak
  terstruktur.

| Task     | Description                                                                                                                                                                                                                    | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-001 | Buat file `lib/src/core/result/result.dart`. Implementasi sealed class `Result<T>` dengan dua subclass: `Success<T>({required T data})` dan `Failure<T>({required FailureReason reason})`. Gunakan `equatable` untuk equality. | ✅         | 2026-03-30 |
| TASK-002 | Buat file `lib/src/core/result/failure_reason.dart`. Definisikan abstract class `FailureReason` sebagai base untuk semua jenis kegagalan pada aplikasi.                                                                        | ✅         | 2026-03-30 |
| TASK-003 | Buat barrel export `lib/src/core/result/result_types.dart` yang mengekspor `result.dart` dan `failure_reason.dart`.                                                                                                            | ✅         | 2026-03-30 |
| TASK-004 | Buat unit test `test/core/result/result_test.dart`: verify `Success` dan `Failure` dapat dibuat, equality berfungsi via equatable, pattern matching pada sealed class bekerja.                                                 | ✅         | 2026-03-30 |

> **Checkpoint Gate 1**: Phase 1 selesai.
> - `dart analyze lib/src/core/result/`: ✅ No issues
> - `flutter test test/core/result/result_test.dart`: ✅ 15/15 pass
> - User approval: ✅ Lanjut ke Phase 2

### Implementation Phase 2 — Export Format Value Object

- GOAL-002: Membuat value object untuk format export (JPG/PNG) beserta
  properti invariant-nya.

| Task     | Description                                                                                                                                                                                                                                                        | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-005 | Buat file `lib/src/features/signature_workspace/domain/export_format.dart`. Definisikan enum `ExportFormat { jpg, png }` dengan properties: `extension` (`.jpg` / `.png`), `mimeType` (`image/jpeg` / `image/png`), `hasTransparentBackground` (`false` / `true`). | ✅         | 2026-03-30 |
| TASK-006 | Buat unit test `test/features/signature_workspace/domain/export_format_test.dart`: verify setiap enum value mengembalikan extension, mimeType, dan transparency yang benar sesuai spec §4.5 Export Contract.                                                       | ✅         | 2026-03-30 |

> **Checkpoint Gate 2**: Phase 2 selesai.
> - `dart analyze lib/src/features/signature_workspace/domain/`: ✅ No issues
> - `flutter test test/features/signature_workspace/domain/export_format_test.dart`: ✅ 10/10 pass
> - User approval: ✅ Lanjut ke Phase 3

### Implementation Phase 3 — File Name Value Object & Sanitizer

- GOAL-003: Membuat business rule sanitasi nama file yang komprehensif dan
  collision handling.

| Task     | Description                                                                                                                                                                                                                                                                                                                                              | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-007 | Buat file `lib/src/features/signature_workspace/domain/file_name.dart`. Definisikan class `FileName` (value object, extends Equatable) dengan property `value` (String). Constructor melakukan: (1) trim whitespace, (2) replace 9 karakter terlarang dengan `_`, (3) validasi: jika hasil kosong setelah normalisasi, throw `InvalidFileNameException`. | ✅         | 2026-03-30 |
| TASK-008 | Buat file `lib/src/features/signature_workspace/domain/file_name_validator.dart`. Definisikan class `FileNameValidator` dengan method `Result<FileName> validate(String rawInput)` yang mengembalikan `Success(FileName)` atau `Failure(EmptyFileNameFailure)`. Ini memisahkan validasi dari construction.                                               | ✅         | 2026-03-30 |
| TASK-009 | Buat file `lib/src/features/signature_workspace/domain/collision_resolver.dart`. Definisikan class `CollisionResolver` yang memiliki method `String resolve(String baseName, DateTime now)` — mengembalikan `baseName_yyyyMMdd_HHmmss`. Menggunakan `DateTime` sebagai parameter untuk testability (bukan memanggil `DateTime.now()` secara langsung).   | ✅         | 2026-03-30 |
| TASK-010 | Buat unit test `test/features/signature_workspace/domain/file_name_test.dart`: verify trim, sanitization (`Tanda:Tangan?` → `Tanda_Tangan_`), rejection nama kosong (`"   "` → failure).                                                                                                                                                                 | ✅         | 2026-03-30 |
| TASK-011 | Buat unit test `test/features/signature_workspace/domain/file_name_validator_test.dart`: verify `validate("")` → Failure, `validate("  ")` → Failure, `validate("valid name")` → Success.                                                                                                                                                                | ✅         | 2026-03-30 |
| TASK-012 | Buat unit test `test/features/signature_workspace/domain/collision_resolver_test.dart`: verify output format `baseName_20260327_093015` untuk input tertentu.                                                                                                                                                                                            | ✅         | 2026-03-30 |

> **Checkpoint Gate 3**: Phase 3 selesai.
> - `dart analyze lib/src/features/signature_workspace/domain/`: ✅ No issues
> - `flutter test test/features/signature_workspace/domain/file_name_test.dart test/features/signature_workspace/domain/file_name_validator_test.dart test/features/signature_workspace/domain/collision_resolver_test.dart`: ✅ 42/42 pass
> - User approval: ✅ Lanjut ke Phase 4

### Implementation Phase 4 — Color Preset Catalog

- GOAL-004: Membuat catalog 22 warna preset yang menjadi source of truth
  untuk Color Picker.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-013 | Buat file `lib/src/features/signature_workspace/domain/stroke_color.dart`. Definisikan class `StrokeColor` (value object, extends Equatable) dengan properties: `name` (String), `hexValue` (int).                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | ✅         | 2026-03-30 |
| TASK-014 | Buat file `lib/src/features/signature_workspace/domain/color_preset_catalog.dart`. Definisikan class `ColorPresetCatalog` dengan `static const List<StrokeColor> presets` berisi 22 warna sesuai baseline `Konstans.INT_KODE_WARNA`: Hitam (`0xFF000000`), Abu Muda (`0xFFBDBDBD`), Merah (`0xFFF44336`), Pink (`0xFFE91E63`), Ungu Muda (`0xFFBA68C8`), Ungu Tua (`0xFF7B1FA2`), Indigo (`0xFF3F51B5`), Biru Tua (`0xFF1976D2`), Biru Muda (`0xFF03A9F4`), Cyan (`0xFF00BCD4`), Teal (`0xFF009688`), Hijau Tua (`0xFF388E3C`), Hijau Muda (`0xFF8BC34A`), Hijau Lemon (`0xFFCDDC39`), Kuning (`0xFFFFEB3B`), Amber (`0xFFFFC107`), Orange (`0xFFFF9800`), Orange Tua (`0xFFF57C00`), Coklat (`0xFF795548`), Abu Gelap (`0xFF616161`), Biru Abu Gelap (`0xFF455A64`), Biru Abu Terang (`0xFF90A4AE`). Default = Hitam (index 0). | ✅         | 2026-03-30 |
| TASK-015 | Buat unit test `test/features/signature_workspace/domain/color_preset_catalog_test.dart`: verify jumlah preset = 22, urutan sesuai baseline, default = Hitam, setiap hex value sesuai spec DEV-MED-02.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | ✅         | 2026-03-30 |

> **Checkpoint Gate 4**: Phase 4 selesai.
> - `dart analyze lib/src/features/signature_workspace/domain/`: ✅ No issues
> - `flutter test test/features/signature_workspace/domain/color_preset_catalog_test.dart`: ✅ 5/5 pass
> - User approval: ✅ Lanjut ke Phase 5

### Implementation Phase 5 — Save Failure Reason Enum

- GOAL-005: Membuat taxonomy error yang terstruktur sesuai spec infrastructure
  §4.4 Error Taxonomy.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                  | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-016 | Buat file `lib/src/features/signature_workspace/domain/save_failure_reason.dart`. Definisikan enum `SaveFailureReason` implements `FailureReason` dengan values: `emptyFileName`, `emptyCanvas`, `permissionDenied`, `permissionPermanentlyDenied`, `storageUnavailable`, `mediaInsertFailed`, `mediaWriteFailed`, `mediaIndexingTimeout`, `unknownFailure`. | ✅         | 2026-03-30 |
| TASK-017 | Buat unit test `test/features/signature_workspace/domain/save_failure_reason_test.dart`: verify semua 9 values terdefinisi dan enum equality berfungsi.                                                                                                                                                                                                      | ✅         | 2026-03-30 |

> **Checkpoint Gate 5**: Phase 5 selesai.
> - `dart analyze lib/src/features/signature_workspace/domain/`: ✅ No issues
> - `flutter test test/features/signature_workspace/domain/save_failure_reason_test.dart`: ✅ 3/3 pass
> - User approval: ✅ Lanjut ke Phase 6

### Implementation Phase 6 — Domain Barrel Exports & Verifikasi

- GOAL-006: Memastikan domain layer bersih, lengkap, dan tidak memiliki
  dependency terlarang.

| Task     | Description                                                                                                                                                                                                                                           | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-018 | Buat barrel export `lib/src/features/signature_workspace/domain/domain.dart` yang mengekspor semua file domain.                                                                                                                                       | ✅         | 2026-03-30 |
| TASK-019 | Verifikasi: scan semua file di `lib/src/features/signature_workspace/domain/` — pastikan TIDAK ada import `package:flutter/`, `dart:ui`, atau package platform manapun. Hanya `dart:core`, `dart:collection`, dan `package:equatable` yang diizinkan. | ✅         | 2026-03-30 |
| TASK-020 | Jalankan `flutter test test/features/signature_workspace/domain/` — pastikan semua unit tests pass.                                                                                                                                                   | ✅         | 2026-03-30 |
| TASK-021 | Jalankan `flutter analyze` — 0 issues di domain layer.                                                                                                                                                                                                | ✅         | 2026-03-30 |

> **Checkpoint Gate 6**: Phase 6 selesai.
> - Import scan domain: ✅ Tidak ada `package:flutter/`, `dart:ui`, atau package platform
> - `flutter test test/features/signature_workspace/domain/`: ✅ 60/60 pass
> - `dart analyze lib/src/features/signature_workspace/domain/`: ✅ No issues
> - Status plan: ✅ Domain Core Layer selesai

## 3. Alternatives

- **ALT-001**: Menggunakan `freezed` package untuk value objects. Tidak dipilih
  karena menambah dependency code generation yang belum tentu diperlukan
  untuk jumlah domain objects yang sedikit.
- **ALT-002**: Meletakkan sanitizer dan collision resolver di application layer.
  Tidak dipilih karena keduanya adalah pure business rules yang tidak memerlukan
  dependency ke framework atau platform.
- **ALT-003**: Menggunakan `dartz` package untuk `Either` type. Tidak dipilih
  karena custom `Result<T>` lebih sederhana dan lebih selaras dengan prinsip
  kesederhanaan.

## 4. Dependencies

- **DEP-001**: Plan 1 (Project Foundation) — folder structure tersedia.
- **DEP-002**: `equatable` — sudah di-declare pada Plan 1.
- **DEP-003**: Dart core library — satu-satunya dependency yang diizinkan.

## 5. Files

- **FILE-001**: `lib/src/core/result/result.dart` — Generic Result sealed class.
- **FILE-002**: `lib/src/core/result/failure_reason.dart` — Base failure reason.
- **FILE-003**: `lib/src/core/result/result_types.dart` — Barrel export.
- **FILE-004**: `lib/src/features/signature_workspace/domain/export_format.dart` — JPG/PNG enum.
- **FILE-005**: `lib/src/features/signature_workspace/domain/file_name.dart` — FileName value object.
- **FILE-006**: `lib/src/features/signature_workspace/domain/file_name_validator.dart` — Validasi input.
- **FILE-007**: `lib/src/features/signature_workspace/domain/collision_resolver.dart` — Suffix collision.
- **FILE-008**: `lib/src/features/signature_workspace/domain/stroke_color.dart` — StrokeColor value object.
- **FILE-009**: `lib/src/features/signature_workspace/domain/color_preset_catalog.dart` — 22 warna baseline.
- **FILE-010**: `lib/src/features/signature_workspace/domain/save_failure_reason.dart` — Error taxonomy enum.
- **FILE-011**: `lib/src/features/signature_workspace/domain/domain.dart` — Barrel export domain.

## 6. Testing

- **TEST-001**: `Result<T>` — sealed class, equality, pattern matching.
- **TEST-002**: `ExportFormat` — extension, mimeType, transparency per enum.
- **TEST-003**: `FileName` — trim, sanitization 9 karakter terlarang, rejection
  nama kosong.
- **TEST-004**: `FileNameValidator` — valid input → Success, invalid → Failure.
- **TEST-005**: `CollisionResolver` — format suffix `_yyyyMMdd_HHmmss`.
- **TEST-006**: `ColorPresetCatalog` — 22 warna, urutan, default Hitam.
- **TEST-007**: `SaveFailureReason` — 9 values terdefinisi.
- **TEST-008**: Import scan — 0 import terlarang di domain.
- **TEST-009**: `flutter analyze` — 0 issues.

## 7. Risks & Assumptions

- **RISK-001**: Sealed class memerlukan Dart 3.0+. Mitigasi: Flutter stable
  terbaru sudah menggunakan Dart 3.x.
- **RISK-002**: Baseline warna mungkin berbeda jika source code Kotlin berubah.
  Mitigasi: 22 warna telah diverifikasi pada mockup review Round 2
  (DEV-MED-02) dan dikunci.
- **ASSUMPTION-001**: `DateTime` untuk collision suffix akan di-inject melalui
  parameter, bukan dipanggil langsung — ini memungkinkan deterministic testing.
- **ASSUMPTION-002**: Domain layer tidak perlu mengetahui detail platform
  (API level, MediaStore, dll).

## 8. Related Specifications / Further Reading

- [Spec Design Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md) — §4.1 Canvas Contract, §4.2 Color Contract, §4.3 Save Form Contract, §4.4 File Name Contract, §4.5 Export Contract
- [Spec Infrastructure Android Storage](../spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md) — §4.4 Error Taxonomy
- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §CON-ARC-001, §4.1 Layer Contract
- [Review Mockup — DEV-MED-02 Warna Preset](../docs/review-mockup-vs-spec-v1.md) — §4 DEV-MED-02
