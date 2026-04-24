---
goal: Scaffolding Flutter project, dependency management, folder structure, dan konfigurasi dasar Android
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-30
owner: Implementation Architect
status: Completed
tags:
  - feature
  - foundation
  - scaffolding
  - flutter
  - android
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)

<!-- markdownlint-disable -->
Dokumen ini menetapkan rencana implementasi untuk membuat fondasi project
Flutter Android dari nol. Fondasi ini mencakup scaffolding project, konfigurasi
`pubspec.yaml`, pembuatan folder structure sesuai arsitektur target 4-layer
Clean Architecture, konfigurasi Android build, dan setup tooling dasar.

Plan ini adalah **starting point** untuk seluruh plan lainnya. Tidak ada plan
lain yang dapat dimulai sebelum fondasi ini selesai dan terverifikasi.

### Catatan Adaptasi (2026-03-30)

> **Plan ini diadaptasi dari asumsi project baru (`flutter create`) ke kondisi
> project yang sudah ada.** Beberapa task disesuaikan karena project Flutter
> sudah ter-scaffold dengan konfigurasi default. Perubahan ditandai dengan
> prefix **[ADAPTED]** pada deskripsi task yang berubah.

**Kondisi project saat ini:**

- Project sudah ada dengan nama `tanda_tangan_digital_flutter` (belum
  `ttd_digital`)
- Folder platform non-Android masih ada: `ios/`, `web/`, `linux/`, `macos/`,
  `windows/`
- `lib/main.dart` masih berisi boilerplate counter app
- Tidak ada folder `lib/src/` — seluruh arsitektur folder belum dibuat
- Dependencies inti sebagian besar sudah ada di `pubspec.yaml`, tapi:
  - `bloc_test` salah posisi (di `dependencies`, seharusnya
    `dev_dependencies`)
  - `mocktail` belum ditambahkan
  - Ada dependency tambahan di luar scope Plan 1: `cupertino_icons`, `path`,
    `intl`, `error_stack`
- `android/app/build.gradle.kts`: `applicationId = "gulajava.tandatangan"`,
  `namespace = "com.example.tanda_tangan_digital_flutter"` — perlu
  disesuaikan
- `analysis_options.yaml`: base include sudah ada, custom lint rules belum
  aktif
- **SEC-001 VIOLATION**: File `key_tandatangandigital.jks` (signing key) ada
  di root project — harus ditambahkan ke `.gitignore`

## 1. Requirements & Constraints

- **REQ-001**: Project harus dibuat menggunakan `flutter create` dengan target
  Android only.
- **REQ-002**: Folder structure harus mengikuti `spec-architecture` §4.2
  Recommended Folder Structure secara eksak.
- **REQ-003**: Layer separation harus tercermin pada struktur folder:
  `presentation`, `application`, `domain`, `infrastructure`.
- **REQ-004**: `pubspec.yaml` harus mencantumkan dependency inti yang sudah
  diputuskan pada spec: `flutter_bloc`, `flutter_screenutil`, `equatable`.
- **REQ-005**: `minSdkVersion` dan `targetSdkVersion` mengikuti default Flutter
  framework (`flutter.minSdkVersion` dan `flutter.targetSdkVersion`).
- **SEC-001**: Tidak boleh ada credential atau secret yang di-commit ke
  repository.
- **CON-001**: Target platform hanya Android — iOS, web, desktop, dan platform
  lain harus di-disable atau tidak di-generate.
- **CON-002**: Dependency pihak ketiga hanya yang sudah disepakati pada spec.
  Tidak boleh menambah library di luar scope tanpa persetujuan.
- **CON-003**: `flutter_screenutil` hanya sebagai helper design token, bukan
  fondasi layout (REQ-ARC-012, CON-ARC-005).
- **GUD-001**: Gunakan `analysis_options.yaml` dengan lint rules ketat untuk
  menjaga kualitas kode sejak awal.
- **GUD-002**: Gunakan nama modul yang meneriakkan domain fitur, bukan nama
  framework (GUD-ARC-003).
- **PAT-001**: Ikuti pola Clean Architecture 4-layer:
  `presentation → application → domain → infrastructure`.

## 2. Implementation Steps

### Implementation Phase 1 — Flutter Project Scaffolding

- GOAL-001: Menyesuaikan project Flutter yang sudah ada agar memiliki
  konfigurasi Android-only yang bersih dan siap dikembangkan.

| Task     | Description                                                                                                                                                                                                                                                                                         | Completed | Date |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---- |
| TASK-001 | **[ADAPTED]** Project sudah ada — tidak perlu `flutter create`. Rename package name di `pubspec.yaml` dari `tanda_tangan_digital_flutter` ke `ttd_digital`. Update semua referensi import yang menggunakan nama package lama. Tambahkan `key_tandatangandigital.jks` ke `.gitignore` (fix SEC-001). | ✅ | 2026-03-30 |
| TASK-002 | Hapus folder platform selain `android/`: `ios/`, `web/`, `linux/`, `macos/`, `windows/`. Pastikan hanya folder `android/` yang tersisa di root project. | ✅ | 2026-03-30 |
| TASK-003 | Bersihkan file boilerplate: hapus konten default `lib/main.dart`, hapus `test/widget_test.dart` default. Ganti `lib/main.dart` dengan entry point minimal (`void main() => runApp(const App())`). | ✅ | 2026-03-30 |

### Implementation Phase 2 — Folder Structure Sesuai Arsitektur Target

- GOAL-002: Membuat seluruh folder structure sesuai `spec-architecture` §4.2
  agar setiap plan berikutnya langsung bekerja pada folder yang benar.

| Task     | Description                                                                                                                                                                                                                                            | Completed | Date |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---- |
| TASK-004 | Buat folder `lib/src/app/` beserta file placeholder: `app.dart`, `router.dart`. Buat sub-folder `lib/src/app/theme/` dan `lib/src/app/responsive/` dengan file placeholder: `breakpoints.dart`, `layout_tokens.dart`.                                  | ✅ | 2026-03-30 |
| TASK-005 | Buat folder `lib/src/core/` beserta sub-folder: `error/`, `result/`, `utils/`. Tambahkan file barrel export `core.dart` di `lib/src/core/`.                                                                                                            | ✅ | 2026-03-30 |
| TASK-006 | Buat folder feature `lib/src/features/splash/presentation/cubit/`. Tambahkan file placeholder `.gitkeep` atau barrel export.                                                                                                                           | ✅ | 2026-03-30 |
| TASK-007 | Buat folder feature `lib/src/features/main_menu/presentation/cubit/`. Tambahkan file placeholder.                                                                                                                                                      | ✅ | 2026-03-30 |
| TASK-008 | Buat folder feature `lib/src/features/signature_workspace/` dengan sub-folder lengkap: `presentation/cubit/`, `presentation/widgets/`, `application/`, `domain/`, `infrastructure/`. Ini adalah feature paling kompleks dan membutuhkan semua 4 layer. | ✅ | 2026-03-30 |
| TASK-009 | Buat folder feature `lib/src/features/help/presentation/` dan `lib/src/features/about/presentation/`. Tambahkan file placeholder.                                                                                                                      | ✅ | 2026-03-30 |

### Implementation Phase 3 — Dependency & Build Configuration

- GOAL-003: Mengkonfigurasi `pubspec.yaml`, Android build settings, dan lint
  rules agar project siap untuk fase development berikutnya.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | Completed | Date |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---- |
| TASK-010 | **[ADAPTED]** Konfigurasi `pubspec.yaml`: (1) rename `name` ke `ttd_digital`, (2) update `description` sesuai PRD, (3) pindahkan `bloc_test` dari `dependencies` ke `dev_dependencies`, (4) tambahkan `mocktail` ke `dev_dependencies`, (5) hapus dependency di luar scope Plan 1 (`cupertino_icons`, `path`, `intl`, `error_stack`). Catatan: `google_fonts` dipertahankan karena tercantum di Migration Handoff Key Dependencies untuk Plan 2. Dependencies inti sudah ada: `flutter_bloc`, `equatable`, `flutter_screenutil`. | ✅ | 2026-03-30 |
| TASK-011 | **[ADAPTED]** Konfigurasi `android/app/build.gradle.kts` (bukan `.gradle` — project menggunakan Kotlin DSL): (1) ubah `namespace` dari `com.example.tanda_tangan_digital_flutter` ke `com.gulajava.ttd_digital`, (2) ubah `applicationId` dari `gulajava.tandatangan` ke `com.gulajava.ttd_digital`. Catatan: `minSdk` dan `targetSdk` sudah menggunakan `flutter.minSdkVersion`/`flutter.targetSdkVersion` ✅. Juga dipindahkan `MainActivity.kt` ke direktori `com/gulajava/ttd_digital/` dan diupdate package declaration-nya. | ✅ | 2026-03-30 |
| TASK-012 | **[ADAPTED]** Update `analysis_options.yaml` yang sudah ada: base include `package:flutter_lints/flutter.yaml` sudah aktif ✅. Tambahkan custom lint rules yang belum aktif: `prefer_const_constructors: true`, `prefer_const_declarations: true`, `avoid_print: true`, `prefer_final_locals: true`.                                                                                                                                                                                                                              | ✅ | 2026-03-30 |

### Implementation Phase 4 — Verifikasi Fondasi

- GOAL-004: Memastikan project dapat di-compile, folder structure benar, dan
  lint rules aktif sebelum diserahkan ke plan berikutnya.

| Task     | Description                                                                                                                                                                                                                     | Completed | Date |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---- |
| TASK-013 | **[ADAPTED]** Jalankan `flutter pub get` dan pastikan semua dependency resolve tanpa error. Ditemukan version conflict: `bloc_test ^10.0.0` membutuhkan `mocktail ^1.0.0`, sedangkan nilai awal `^0.3.0`. Fix: update `mocktail` ke `^1.0.4` di `pubspec.yaml`. Hasil: `Got dependencies!` ✅ | ✅ | 2026-03-30 |
| TASK-014 | Jalankan `flutter analyze` dan pastikan tidak ada lint error atau warning. Hasil: `No issues found! (ran in 1.2s)` ✅ | ✅ | 2026-03-30 |
| TASK-015 | Jalankan `flutter build apk --debug` dan pastikan project dapat di-compile menjadi APK debug tanpa error. Hasil: `√ Built build\app\outputs\flutter-apk\app-debug.apk` (325.2s) ✅ | ✅ | 2026-03-30 |
| TASK-016 | Verifikasi folder structure: pastikan semua folder yang dibuat pada Phase 2 ada dan sesuai dengan `spec-architecture` §4.2. Hasil: semua 25 direktori di `lib/src/` 100% match spec §4.2 ✅ | ✅ | 2026-03-30 |

## 3. Alternatives

- **ALT-001**: Menggunakan `very_good_cli` dari VGV untuk scaffolding project
  dengan opini yang lebih ketat. Tidak dipilih karena menambah dependency
  tooling dan opini yang belum tentu selaras dengan arsitektur target spec.
- **ALT-002**: Menambahkan `get_it` atau `injectable` sebagai DI container
  sejak awal. Tidak dipilih karena v1 menggunakan constructor injection
  manual via `BlocProvider` / `RepositoryProvider` (GUD-ARC-001, GUD-ARC-002).
- **ALT-003**: Menggunakan `riverpod` sebagai state management. Tidak dipilih
  karena spec REQ-ARC-009 secara eksplisit menetapkan `BLoC Cubit`.

## 4. Dependencies

- **DEP-001**: Flutter SDK stable channel (versi terbaru saat implementasi).
- **DEP-002**: `flutter_bloc` — state management resmi per REQ-ARC-009.
- **DEP-003**: `equatable` — value equality untuk BLoC state classes.
- **DEP-004**: `flutter_screenutil` — helper design token per REQ-ARC-012.
- **DEP-005**: `bloc_test` — testing framework untuk Cubit state tests.
- **DEP-006**: `mocktail` — mocking framework untuk unit dan widget tests.
- **DEP-007**: Android SDK — build tools, platform tools sesuai default Flutter.

## 5. Files

- **FILE-001**: `lib/main.dart` — Entry point aplikasi dengan `runApp`.
- **FILE-002**: `lib/src/app/app.dart` — Root widget `MaterialApp` (placeholder).
- **FILE-003**: `lib/src/app/router.dart` — Router placeholder.
- **FILE-004**: `lib/src/app/theme/` — Direktori theme (diisi pada Plan 2).
- **FILE-005**: `lib/src/app/responsive/breakpoints.dart` — Breakpoint
  definitions placeholder.
- **FILE-006**: `lib/src/app/responsive/layout_tokens.dart` — Layout token
  placeholder.
- **FILE-007**: `lib/src/core/error/` — Direktori error handling.
- **FILE-008**: `lib/src/core/result/` — Direktori result types.
- **FILE-009**: `lib/src/core/utils/` — Direktori utility functions.
- **FILE-010**: `lib/src/features/splash/` — Feature splash.
- **FILE-011**: `lib/src/features/main_menu/` — Feature main menu.
- **FILE-012**: `lib/src/features/signature_workspace/` — Feature workspace
  (4 layer penuh).
- **FILE-013**: `lib/src/features/help/` — Feature help.
- **FILE-014**: `lib/src/features/about/` — Feature about.
- **FILE-015**: `pubspec.yaml` — Dependency manifest.
- **FILE-016**: `analysis_options.yaml` — Lint rules.
- **FILE-017**: `android/app/build.gradle.kts` — Android build configuration
  (Kotlin DSL).

## 6. Testing

- **TEST-001**: `flutter pub get` harus berhasil tanpa error — membuktikan
  dependency graph valid.
- **TEST-002**: `flutter analyze` harus menghasilkan 0 issues — membuktikan
  lint rules aktif dan kode bersih.
- **TEST-003**: `flutter build apk --debug` harus menghasilkan APK — membuktikan
  project dapat di-compile.
- **TEST-004**: Verifikasi folder structure terhadap spec §4.2 — membuktikan
  arsitektur target sudah ter-scaffold.

## 7. Risks & Assumptions

- **RISK-001**: Versi Flutter SDK saat implementasi mungkin mengubah default
  `minSdkVersion` atau `targetSdkVersion`. Mitigasi: periksa release notes
  Flutter dan pastikan default sesuai CON-ARC-004.
- **RISK-002**: Dependency conflict antara `flutter_bloc`, `equatable`, dan
  `flutter_screenutil` pada versi terbaru. Mitigasi: gunakan versi yang
  kompatibel dan jalankan `flutter pub get` sebelum melanjutkan.
- **RISK-003**: File `key_tandatangandigital.jks` (signing key) ditemukan di
  root project dan mungkin sudah ter-commit ke Git. Mitigasi: tambahkan ke
  `.gitignore` di TASK-001. Pertimbangkan untuk menghapus dari Git history
  jika repository bersifat publik.
- **ASSUMPTION-001**: Developer memiliki Flutter SDK stable terbaru yang
  ter-install dan dikonfigurasi dengan benar.
- **ASSUMPTION-002**: Android SDK dan build tools sudah tersedia di environment
  development.
- **ASSUMPTION-003**: Project akan menggunakan Git untuk version control.

## 8. Related Specifications / Further Reading

- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §4.1 Layer Contract, §4.2 Folder Structure, §4.3 Gateway Contracts
- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.2 Design Token Contract (input untuk Plan 2)
- [PRD Migrasi Kotlin ke Flutter](../docs/prd-draft-migrasi-kotlin-ke-flutter.md) — §8 Technical Considerations
