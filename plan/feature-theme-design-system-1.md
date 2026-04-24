---
goal: Implementasi Material 3 theme, color scheme, typography, design tokens, dan responsive framework
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-30
owner: Implementation Architect
status: Completed
tags:
  - feature
  - theme
  - design-system
  - material3
  - responsive
  - typography
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)

<!-- markdownlint-disable -->
Dokumen ini menetapkan rencana implementasi untuk membangun design system
aplikasi berbasis Material 3. Cakupannya meliputi `ThemeData`, `ColorScheme`
light/dark, typography scale (Manrope + Inter), spacing dan radius tokens,
setup `flutter_screenutil` sebagai helper token, serta responsive breakpoint
framework.

Design system ini menjadi fondasi visual untuk **seluruh surface** pada
aplikasi dan harus selesai sebelum plan UI manapun dimulai.

## 1. Requirements & Constraints

- **REQ-001**: Theme harus menggunakan Material 3 (`useMaterial3: true`)
  sesuai REQ-VIS-012.
- **REQ-002**: Color roles harus mengikuti `spec-visual-direction` §4.2
  Design Token Contract — `primaryBrand` (hijau `#005232`), `accentWarm`
  (oranye-koral `#a43c12`), `surfaceBase`, `textPrimary`, `textSecondary`,
  `outlineSubtle`.
- **REQ-003**: Typography harus menggunakan Manrope (display/headline) dan
  Inter (body/label) sesuai Design System `DESIGN.md`.
- **REQ-004**: Spacing tokens harus sesuai spec §4.2: `spaceXs` (8dp),
  `spaceSm` (12dp), `spaceMd` (16dp), `spaceLg` (24dp), `spaceXl` (32dp).
- **REQ-005**: Radius tokens: `radiusCard` (12-16dp), `radiusSheet` (20-24dp).
- **REQ-006**: `flutter_screenutil` hanya boleh dipakai sebagai helper untuk
  font, spacing, radius, dan token UI — bukan fondasi layout
  (REQ-ARC-012, CON-ARC-005).
- **REQ-007**: Responsive breakpoints harus didefinisikan menggunakan
  `LayoutBuilder`, `MediaQuery.sizeOf`, dan lebar layar — bukan
  `flutter_screenutil` (GUD-ARC-004).
- **REQ-008**: Semua warna harus diakses via `Theme.of(context)` — dilarang
  hardcode hex di widget (instruksi Flutter UI/UX).
- **SEC-001**: Tidak boleh ada font atau aset yang melanggar lisensi.
- **CON-001**: Dark mode theme harus tersedia walau belum ditampilkan sebagai
  toggle pada v1 — ini memastikan infrastruktur siap.
- **CON-002**: Responsive container max widths harus sesuai
  `spec-visual-direction` §4.4: Main Menu `~720dp`, Workspace `~840dp`,
  Sheet/Dialog `~560dp`.
- **GUD-001**: Gunakan `const` constructor untuk semua token value.
- **PAT-001**: Gunakan `ColorScheme.fromSeed()` atau custom `ColorScheme`
  yang di-derive dari `primaryBrand`.

### Catatan Deviasi dari Spec

- **NOTE-SPEC-001**: `spec-architecture` §4.4 mendefinisikan
  `ResponsiveBreakpoint` sebagai kontrak responsive. Plan ini mengimplementasi
  fungsionalitas yang **setara** menggunakan enum `DeviceCategory` (untuk
  klasifikasi ukuran layar) dan class `LayoutTokens` (untuk max content width
  per surface). Penamaan berbeda tetapi perilaku dan kontrak yang dijanjikan
  spec terpenuhi secara fungsional.

## 2. Implementation Steps

### Implementation Phase 1 — Color Scheme

- GOAL-001: Membuat `ColorScheme` light dan dark yang selaras dengan
  brand direction "Digital Atelier".

| Task     | Description                                                                                                                                                                                                                                                                                                                                                | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/app/theme/app_color_scheme.dart`. Definisikan class `AppColorScheme` dengan static methods `light()` dan `dark()` yang mengembalikan `ColorScheme`. Gunakan `ColorScheme.fromSeed(seedColor: Color(0xFF005232))` sebagai basis, lalu override role-role kritis: `primary`, `secondary` (0xFFa43c12), `surface`, `onSurface`, `outline`. | ✅         | 2026-03-30 |
| TASK-002 | Definisikan const color values untuk role tambahan yang tidak ter-mapping langsung ke `ColorScheme`: `textSecondary`, `outlineSubtle`, `surfaceBase`. Simpan sebagai extension pada `ColorScheme` di file yang sama.                                                                                                                                       | ✅         | 2026-03-30 |
| TASK-003 | Buat unit test `test/app/theme/app_color_scheme_test.dart`: verify `light()` dan `dark()` mengembalikan `ColorScheme` valid, `primary` sesuai seed, `secondary` sesuai accent warm. Hasil: 11/11 tests pass ✅                                                                                                                                              | ✅         | 2026-03-30 |

### Implementation Phase 2 — Typography

- GOAL-002: Membuat `TextTheme` dengan Manrope (display/headline) dan
  Inter (body/label) sesuai Design System.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                    | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-004 | Tambahkan package `google_fonts` ke `pubspec.yaml` (atau bundle font file secara lokal di `assets/fonts/`). Pastikan font Manrope dan Inter tersedia. `google_fonts: ^8.0.2` sudah ada sejak Plan 1 ✅                                                                                                                                                          | ✅         | 2026-03-30 |
| TASK-005 | Buat file `lib/src/app/theme/app_typography.dart`. Definisikan `TextTheme` lengkap: `displayLarge/Medium/Small` menggunakan Manrope, `headlineLarge/Medium/Small` menggunakan Manrope, `titleLarge/Medium/Small` menggunakan Inter, `bodyLarge/Medium/Small` menggunakan Inter, `labelLarge/Medium/Small` menggunakan Inter.                                   | ✅         | 2026-03-30 |
| TASK-006 | Pastikan mapping typography role dari spec terpenuhi: `headlineSurface` → `headlineMedium`, `titleSection` → `titleLarge`, `bodyPrimary` → `bodyLarge`, `labelAction` → `labelLarge`, `labelMeta` → `labelSmall`. Dokumentasikan mapping ini sebagai komentar di file. ✅                                                                                       | ✅         | 2026-03-30 |
| TASK-007 | Buat unit test `test/app/theme/app_typography_test.dart`: verify `TextTheme` memiliki fontFamily Manrope untuk headline/display dan Inter untuk body/label. Catatan: ditambahkan `TestWidgetsFlutterBinding.ensureInitialized()` + `GoogleFonts.config.allowRuntimeFetching = false` untuk kompatibilitas google_fonts di unit test. Hasil: 23/23 tests pass ✅ | ✅         | 2026-03-30 |

### Implementation Phase 3 — Spacing, Radius, dan Elevation Tokens

- GOAL-003: Membuat design token constants yang reusable dan `const`.

| Task     | Description                                                                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-008 | Buat file `lib/src/app/theme/app_spacing.dart`. Definisikan abstract class `AppSpacing` dengan `const` static values: `xs = 8.0`, `sm = 12.0`, `md = 16.0`, `lg = 24.0`, `xl = 32.0`. Semua value dalam logical pixels.                                                                     | ✅         | 2026-03-30 |
| TASK-009 | Buat file `lib/src/app/theme/app_radius.dart`. Definisikan abstract class `AppRadius` dengan `const` static `BorderRadius` values: `card = BorderRadius.all(Radius.circular(14.0))`, `sheet = BorderRadius.all(Radius.circular(22.0))`, `button = BorderRadius.all(Radius.circular(12.0))`. | ✅         | 2026-03-30 |
| TASK-010 | Buat file `lib/src/app/theme/app_elevation.dart`. Definisikan abstract class `AppElevation` dengan `const` static double values: `soft = 1.0`, `card = 2.0`. Sesuai spec yang menghindari shadow berat.                                                                                     | ✅         | 2026-03-30 |

### Implementation Phase 4 — ThemeData Assembly

- GOAL-004: Menggabungkan seluruh token menjadi `ThemeData` light dan dark
  yang siap dipakai `MaterialApp`.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                               | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-011 | Buat file `lib/src/app/theme/app_theme.dart`. Definisikan class `AppTheme` dengan static methods `light()` dan `dark()` yang mengembalikan `ThemeData`. Compose dari: `colorScheme` (dari Phase 1), `textTheme` (dari Phase 2), `useMaterial3: true`, `cardTheme` (menggunakan `AppRadius.card`), `bottomSheetTheme` (menggunakan `AppRadius.sheet`), `appBarTheme`, `elevatedButtonTheme`. Catatan: `CardTheme` diganti `CardThemeData` (Flutter 3.24+ breaking change). | ✅         | 2026-03-30 |
| TASK-012 | Buat barrel export `lib/src/app/theme/theme.dart` yang mengekspor semua file theme: `app_theme.dart`, `app_color_scheme.dart`, `app_typography.dart`, `app_spacing.dart`, `app_radius.dart`, `app_elevation.dart`.                                                                                                                                                                                                                                                        | ✅         | 2026-03-30 |
| TASK-013 | Update `lib/src/app/app.dart`: gunakan `MaterialApp` dengan `theme: AppTheme.light()`, `darkTheme: AppTheme.dark()`, `themeMode: ThemeMode.system`.                                                                                                                                                                                                                                                                                                                       | ✅         | 2026-03-30 |
| TASK-014 | Buat widget test `test/app/theme/app_theme_test.dart`: verify `ThemeData` light dan dark valid, `useMaterial3` true, `colorScheme.primary` sesuai, `textTheme` memiliki fontFamily yang benar. Hasil: 19/19 tests pass ✅                                                                                                                                                                                                                                                  | ✅         | 2026-03-30 |

### Implementation Phase 5 — flutter_screenutil Setup

- GOAL-005: Mengkonfigurasi `flutter_screenutil` sebagai helper token
  terbatas.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                               | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-015 | Konfigurasi `ScreenUtilInit` di `app.dart` sebelum `MaterialApp`. Set design size sesuai referensi smartphone (misalnya `360x800`). Pastikan `ScreenUtilInit` hanya digunakan untuk `sp()` (font scaling) dan `r()` (radius scaling), bukan `w()` atau `h()` untuk structural layout. Catatan: `builder: (_, __)` diganti `builder: (context, _)` karena lint `unnecessary_underscores`.  | ✅         | 2026-03-30 |
| TASK-016 | Buat file `lib/src/app/theme/app_dimens.dart` yang menyediakan scaled token menggunakan `flutter_screenutil`: `AppDimens.fontSm`, `AppDimens.fontMd`, `AppDimens.fontLg`, dll. Ini menjadi satu-satunya tempat `flutter_screenutil` diakses. Widget lain mengakses via `AppDimens`, bukan memanggil `.sp()` langsung. Barrel `theme.dart` diupdate untuk menyertakan `app_dimens.dart`. ✅ | ✅         | 2026-03-30 |

### Implementation Phase 6 — Responsive Breakpoint Framework

- GOAL-006: Membuat responsive framework berbasis constraint dan lebar
  layar sesuai spec.

| Task     | Description                                                                                                                                                                                                                                                                                                                | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-017 | Implementasi `lib/src/app/responsive/breakpoints.dart`: definisikan enum `DeviceCategory { smartphone, tablet }` dan fungsi `DeviceCategory resolveCategory(double screenWidth)` berdasarkan breakpoint lebar (misalnya: `< 600dp` = smartphone, `>= 600dp` = tablet). Sesuai GUD-ARC-004.                                 | ✅         | 2026-03-30 |
| TASK-018 | Implementasi `lib/src/app/responsive/layout_tokens.dart`: definisikan class `LayoutTokens` yang menyediakan max content width per surface berdasarkan `DeviceCategory`: `mainMenuMaxWidth` (720dp), `workspaceMaxWidth` (840dp), `sheetMaxWidth` (560dp). Sesuai spec §4.4 Responsive Container Contract.                  | ✅         | 2026-03-30 |
| TASK-019 | Buat reusable widget `lib/src/app/responsive/responsive_container.dart`: widget wrapper yang menggunakan `LayoutBuilder` atau `MediaQuery.sizeOf` untuk menerapkan max width dan centering secara otomatis. Widget ini akan dipakai oleh semua surface.                                                                    | ✅         | 2026-03-30 |
| TASK-020 | Buat unit test `test/app/responsive/breakpoints_test.dart`: verify `resolveCategory` mengembalikan `smartphone` untuk width `< 600` dan `tablet` untuk `>= 600`. Hasil: 9/9 tests pass ✅                                                                                                                                   | ✅         | 2026-03-30 |
| TASK-021 | Buat widget test `test/app/responsive/responsive_container_test.dart`: verify container menerapkan max width yang sesuai pada layar lebar. Catatan teknis: gunakan `tester.view.physicalSize` (bukan `setSurfaceSize`) dan `find.descendant(of: ResponsiveContainer)` untuk finder yang presisi. Hasil: 10/10 tests pass ✅ | ✅         | 2026-03-30 |

### Implementation Phase 7 — Verifikasi Integrasi Theme

- GOAL-007: Memastikan seluruh design system terintegrasi dan dapat
  digunakan oleh plan selanjutnya.

| Task     | Description                                                                                                                                                                             | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-022 | Jalankan `flutter analyze` — pastikan 0 issues. Hasil: **No issues found!** ✅                                                                                                           | ✅         | 2026-03-30 |
| TASK-023 | Jalankan `flutter test` — pastikan semua test dari Phase 1-6 pass. Hasil: **72/72 tests pass** (11 color + 23 typography + 19 theme + 9 breakpoints + 10 responsive_container) ✅        | ✅         | 2026-03-30 |
| TASK-024 | Verifikasi visual: jalankan app pada emulator, pastikan `MaterialApp` menggunakan theme yang benar (warna primary hijau, typography Manrope di headline). Ini adalah smoke test manual. |           |            |

## 3. Alternatives

- **ALT-001**: Menggunakan hardcoded `Color` values di setiap widget. Tidak
  dipilih karena melanggar prinsip DRY dan instruksi Flutter UI/UX yang
  mewajibkan `Theme.of(context)`.
- **ALT-002**: Tidak menggunakan `flutter_screenutil` sama sekali. Tidak dipilih
  karena spec REQ-ARC-012 tetap mengizinkannya sebagai helper token.
- **ALT-003**: Menggunakan `flex_color_scheme` package. Tidak dipilih karena
  menambah dependency di luar keputusan spec.

## 4. Dependencies

- **DEP-001**: Plan 1 (Project Foundation) — folder structure dan dependency
  sudah tersedia.
- **DEP-002**: `flutter_screenutil` — sudah di-declare pada Plan 1.
- **DEP-003**: `google_fonts` atau font files lokal — untuk Manrope dan Inter.
- **DEP-004**: Mockup `DESIGN.md` — referensi hex values dan font choices.

## 5. Files

- **FILE-001**: `lib/src/app/theme/app_color_scheme.dart` — ColorScheme light
  dan dark.
- **FILE-002**: `lib/src/app/theme/app_typography.dart` — TextTheme dengan
  Manrope + Inter.
- **FILE-003**: `lib/src/app/theme/app_spacing.dart` — Spacing token constants.
- **FILE-004**: `lib/src/app/theme/app_radius.dart` — Radius token constants.
- **FILE-005**: `lib/src/app/theme/app_elevation.dart` — Elevation tokens.
- **FILE-006**: `lib/src/app/theme/app_theme.dart` — ThemeData assembly.
- **FILE-007**: `lib/src/app/theme/app_dimens.dart` — ScreenUtil scaled tokens.
- **FILE-008**: `lib/src/app/theme/theme.dart` — Barrel export.
- **FILE-009**: `lib/src/app/responsive/breakpoints.dart` — Device category
  resolver.
- **FILE-010**: `lib/src/app/responsive/layout_tokens.dart` — Max content width
  per surface.
- **FILE-011**: `lib/src/app/responsive/responsive_container.dart` — Reusable
  responsive wrapper.
- **FILE-012**: `lib/src/app/app.dart` — Updated dengan theme dan ScreenUtil.

## 6. Testing

- **TEST-001**: Unit test `AppColorScheme` — light/dark valid, primary dan
  secondary sesuai spec.
- **TEST-002**: Unit test `AppTypography` — fontFamily Manrope untuk
  display/headline, Inter untuk body/label.
- **TEST-003**: Unit test `AppTheme` — ThemeData valid, useMaterial3 true.
- **TEST-004**: Unit test breakpoints — `resolveCategory` menghasilkan enum
  yang benar.
- **TEST-005**: Widget test `ResponsiveContainer` — max width diterapkan pada
  layar lebar.
- **TEST-006**: `flutter analyze` — 0 issues.
- **TEST-007**: Smoke test manual — visual theme diterapkan pada emulator.

## 7. Risks & Assumptions

- **RISK-001**: Font Manrope atau Inter mungkin tidak tersedia di `google_fonts`
  versi terbaru. Mitigasi: bundle font files secara lokal di `assets/fonts/`.
- **RISK-002**: `ColorScheme.fromSeed` mungkin menghasilkan tint yang tidak
  sesuai ekspektasi. Mitigasi: override manual pada role kritis.
- **ASSUMPTION-001**: Design system "Digital Atelier" dari mockup `DESIGN.md`
  sudah final dan disetujui.
- **ASSUMPTION-002**: Dark mode tidak perlu di-toggle oleh pengguna pada v1
  tetapi infrastruktur harus siap.

## 8. Related Specifications / Further Reading

- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.1 Visual Direction Contract, §4.2 Design Token Contract, §4.4 Responsive Container Contract
- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §REQ-ARC-011, §REQ-ARC-012, §GUD-ARC-004
- [Mockup Design System DESIGN.md](../docs/mockups/verity_flow/DESIGN.md) — Hex values, font choices, visual direction
