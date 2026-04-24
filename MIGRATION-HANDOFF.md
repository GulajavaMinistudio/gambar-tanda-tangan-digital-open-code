---
applyTo: "**"
---

# Migration Handoff — Kotlin → Flutter v1.0

## Konteks Project

Project ini adalah **migrasi aplikasi Tanda Tangan Digital** dari native
Android (Kotlin) ke Flutter, dengan target **Android-only** pada v1.0. Nama
brand: **TTDigital**. Aplikasi ini adalah utilitas offline-first untuk
membuat tanda tangan digital, menyimpannya sebagai JPG (latar putih) atau PNG
(latar transparan) ke galeri perangkat Android.

### Tujuan Migrasi v1.0

- **Feature parity** 100% dengan versi Kotlin yang sudah ada
- **Bukan** penambahan fitur baru — hanya migrasi fungsionalitas existing
- Target: Android API 24+ (minSdk 24, targetSdk 35)
- Orientasi: Portrait-only

## Arsitektur

- **4-Layer Clean Architecture**: `presentation → application → domain →
  infrastructure`
- **State Management**: BLoC Cubit (`flutter_bloc`)
- **Dependency Injection**: Constructor injection manual via `BlocProvider` /
  `RepositoryProvider` — tanpa service locator (`get_it` / `injectable`)
- **Navigation**: Named routes bawaan Flutter (`Navigator.pushNamed`) yang
  didaftarkan di `MaterialApp.routes` pada `main.dart` — tanpa `go_router`
- **Dependency Rule**: Source code dependencies hanya boleh mengarah ke dalam
  (menuju domain)
- **ScreenUtil**: Hanya sebagai helper font/spacing/radius token, bukan
  fondasi layout
- **Responsive**: `LayoutBuilder` + `MediaQuery.sizeOf` (bukan ScreenUtil)

### Folder Structure Target (lib/)

```text
lib/
├── main.dart
└── src/
    ├── app/
    │   ├── app.dart
    │   ├── route_names.dart
    │   ├── theme/
    │   └── responsive/
    └── features/
        ├── splash/presentation/
        ├── main_menu/presentation/
        ├── signature_workspace/
        │   ├── presentation/
        │   ├── application/
        │   ├── domain/
        │   └── infrastructure/
        ├── help/presentation/
        └── about/presentation/
```

## Status SDLC

| Fase              | Status                            | Artefak                                         |
| ----------------- | --------------------------------- | ----------------------------------------------- |
| PRD               | ✅ Selesai                         | `docs/prd-draft-migrasi-kotlin-ke-flutter.md`   |
| Specification     | ✅ Selesai (8 dokumen)             | `spec/` folder                                  |
| Mockup Design     | ✅ Approved v3.0                   | `docs/mockups/` (9 surface)                     |
| Mockup Review     | ✅ Selesai                         | `docs/review-mockup-vs-spec-v1.md`              |
| Planning          | ✅ Selesai (13 dokumen, 291 tasks) | `plan/` folder                                  |
| Consistency Check | ✅ Selesai                         | Semua path dan catatan deviasi sudah diperbaiki |
| **Coding**        | **⬜ Belum Dimulai**               | —                                               |
| Testing           | ⬜ Belum Dimulai                   | —                                               |
| Documentation     | ⬜ Belum Dimulai                   | —                                               |

## Dokumen Spec (8 Dokumen)

| #   | File                                                                           | Cakupan                                                               |
| --- | ------------------------------------------------------------------------------ | --------------------------------------------------------------------- |
| 1   | `spec/README.md`                                                               | Indeks dan cross-reference seluruh spec                               |
| 2   | `spec/architecture/spec-architecture-flutter-android-target.md`                | 4-layer Clean Architecture, folder structure, gateway contracts, DTOs |
| 3   | `spec/design/spec-design-feature-parity-and-user-flows.md`                     | Flow matrix, feature parity mapping Kotlin→Flutter                    |
| 4   | `spec/design/spec-design-signature-canvas-and-export.md`                       | Canvas behavior, export rules, file naming                            |
| 5   | `spec/design/spec-design-visual-direction-and-wireframes.md`                   | Visual direction "Digital Atelier", design tokens, wireframes         |
| 6   | `spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md` | Android storage API, permission flow, error taxonomy                  |
| 7   | `spec/process/spec-process-parity-validation-matrix.md`                        | Parity checklist Kotlin vs Flutter                                    |
| 8   | `spec/process/spec-process-release-cutover-kotlin-to-flutter.md`               | Release strategy, cutover plan                                        |
| 9   | `spec/schema/spec-schema-telemetry-events.md`                                  | Telemetry event schema                                                |

## Dokumen Planning (13 Dokumen — Urutan Eksekusi)

Planning harus dieksekusi **secara berurutan** sesuai nomor di bawah ini.
Dependencies antar plan bersifat sequential — plan N+1 bergantung pada output
plan N.

| #   | File                                                    | Cakupan                                                    | Tasks |
| --- | ------------------------------------------------------- | ---------------------------------------------------------- | ----- |
| 1   | `plan/feature-project-foundation-1.md`                  | Flutter project setup, pubspec, folder structure           | ~20   |
| 2   | `plan/feature-theme-design-system-1.md`                 | Material 3 theme, colors, typography, responsive framework | ~22   |
| 3   | `plan/feature-navigation-routing-1.md`                  | Named routes, route definitions, transitions               | ~18   |
| 4   | `plan/feature-domain-core-layer-1.md`                   | Value objects, business rules, result types                | ~25   |
| 5   | `plan/feature-application-usecases-1.md`                | Use cases, DTOs, gateway interfaces                        | ~20   |
| 6   | `plan/infrastructure-android-storage-permission-1.md`   | Android storage, permission, MediaStore                    | ~22   |
| 7   | `plan/feature-splash-screen-1.md`                       | Splash screen dengan animasi                               | ~15   |
| 8   | `plan/feature-main-menu-1.md`                           | Main menu page, hero, action cards                         | ~20   |
| 9   | `plan/feature-signature-workspace-canvas-1.md`          | Canvas, CustomPainter, WorkspaceCubit, action row          | ~45   |
| 10  | `plan/feature-color-picker-1.md`                        | Color picker bottom sheet, 22 preset warna                 | ~15   |
| 11  | `plan/feature-save-dialog-export-1.md`                  | Save dialog, format selection, export pipeline             | ~25   |
| 12  | `plan/feature-help-about-surfaces-1.md`                 | Help sheet + About sheet                                   | ~22   |
| 13  | `plan/process-integration-responsive-qa-readiness-1.md` | Integration test, responsive QA, final polish              | ~22   |

**Total: ~291 tasks across 77 implementation phases**

## Catatan Deviasi Spec yang Disengaja

Beberapa plan membuat keputusan arsitektural yang **sengaja berbeda** dari
kontrak spec. Semua sudah didokumentasikan sebagai `NOTE-SPEC-xxx` di
masing-masing plan:

1. **FileNameSanitizer** (Plan 4, Plan 5): Spec §4.3 mendaftarkan sebagai
   gateway interface, tetapi diimplementasi sebagai domain value objects
   (`FileName`, `FileNameValidator`, `CollisionResolver`) karena pure business
   rules tanpa dependency eksternal.

2. **SaveFailureReason** (Plan 4): Diperluas dari 7 (spec) menjadi 9 nilai —
   menambahkan `emptyFileName` dan `emptyCanvas` untuk validasi bisnis
   sebelum interaksi platform.

3. **ImageExporter** (Plan 5): Ditambahkan sebagai gateway interface ke-5 di
   luar daftar spec §4.3 untuk memisahkan canvas capture dari storage.

4. **WorkspaceState** (Plan 5, Plan 9): Spec §4.4 mendefinisikan
   `WorkspaceUiState` + `WorkspaceCubitState` terpisah, tetapi dikonsolidasi
   menjadi satu `WorkspaceState` karena pada pola Cubit, state = UI state.

5. **ResponsiveBreakpoint** (Plan 2): Spec §4.4 menggunakan nama
   `ResponsiveBreakpoint`, diimplementasi sebagai `DeviceCategory` enum +
   `LayoutTokens` class yang setara secara fungsional.

## Mockup Surfaces (9 Surface — Approved v3.0)

| Surface            | Folder Mockup                                |
| ------------------ | -------------------------------------------- |
| Splash Screen      | `docs/mockups/splash_screen_revised/`        |
| Main Menu          | `docs/mockups/main_menu_final_v1.0/`         |
| Workspace (Empty)  | `docs/mockups/workspace_empty_final_v1.0/`   |
| Workspace (Active) | `docs/mockups/workspace_active_final_v1.0/`  |
| Color Picker       | `docs/mockups/color_picker_baseline_parity/` |
| Save Dialog        | `docs/mockups/save_dialog_final_v1.0/`       |
| Help Sheet         | `docs/mockups/help_sheet_final_v1.0/`        |
| About App          | `docs/mockups/about_app_final_v1.0/`         |
| Design System      | `docs/mockups/verity_flow/DESIGN.md`         |

Mockup berformat HTML — buka `code.html` di browser untuk preview visual.

## Instruksi untuk AI

### Cara Memulai Coding

1. Baca `spec/README.md` untuk overview dan cross-reference seluruh spec
2. Mulai dari `plan/feature-project-foundation-1.md` (Plan 1)
3. Eksekusi task secara berurutan per phase per plan
4. Setelah Plan 1 selesai, lanjut Plan 2, dst.
5. Setiap plan memiliki section `Requirements & Constraints`, `Implementation
   Steps` (tasks dalam tabel), `Files` (daftar file yang akan dibuat), dan
   `Testing` (test expectations)

### Aturan Penting

- Jangan skip plan — dependencies bersifat sequential
- Tandai kolom `Completed` dan `Date` pada tabel task setelah selesai
- Perhatikan `NOTE-SPEC-xxx` di setiap plan untuk deviasi yang disengaja
- Semua warna via `Theme.of(context)` — dilarang hardcode hex
- `const` constructor di mana pun memungkinkan
- Domain layer **tidak boleh** import `package:flutter/`
- Test setiap phase sebelum lanjut ke phase berikutnya

### Key Dependencies (pubspec.yaml — dari Plan 1)

- `flutter_bloc` — state management + DI via `BlocProvider`/`RepositoryProvider`
- `flutter_screenutil` — font/spacing helper saja
- `google_fonts` — Manrope + Inter
- `equatable` — value object equality
- `permission_handler` — Android permissions
- `path_provider` — file paths
