---
goal: Implementasi router, navigasi antar-surface, dan flow utama aplikasi
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-30
owner: Implementation Architect
status: Completed
tags:
  - feature
  - navigation
  - routing
  - flutter
  - named-routes
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi untuk sistem navigasi dan routing
aplikasi. Flow utama yang harus dijaga: `Splash → Main Menu → Signature
Workspace`. Surface overlay (Help, About, Color Picker, Save Sheet) ditampilkan
sebagai modal bottom sheet atau dialog, bukan sebagai route terpisah.

Router ini menjadi backbone navigasi yang menghubungkan semua surface pada
plan-plan selanjutnya.

## 1. Requirements & Constraints

- **REQ-001**: Flow inti harus tetap `Launcher → Splash → Main Menu →
  Signature Workspace → Save` sesuai REQ-FLW-001 dan REQ-ARC-005.
- **REQ-002**: Main menu harus menjadi hub navigasi utama ke workspace, help,
  dan about sesuai REQ-FLW-002.
- **REQ-003**: Permission tidak boleh diminta saat navigasi awal — hanya saat
  save sesuai REQ-FLW-003 dan REQ-FLW-004.
- **REQ-004**: Help dan About harus dapat diakses tanpa mempengaruhi workspace
  state sesuai REQ-FLW-007.
- **CON-001**: Visual redesign tidak boleh membuat flow lebih panjang dari
  baseline existing (CON-FLW-001).
- **CON-002**: Tidak boleh ada bottom navigation, tab bar, wizard, atau
  onboarding pada flow inti (CON-VIS-002).
- **CON-003**: Route hanya mendukung navigasi portrait-only (REQ-VIS-007).
- **GUD-001**: Gunakan surface ringan (modal bottom sheet, dialog) untuk
  Help, About, Color Picker, dan Save Form (GUD-FLW-001).
- **PAT-001**: Router harus menggunakan named routes bawaan Flutter
  (`Navigator.pushNamed` / `Navigator.pushReplacementNamed`) yang didaftarkan
  di `MaterialApp.routes`.

## 2. Implementation Steps

### Implementation Phase 1 — Route Definitions

- GOAL-001: Mendefinisikan seluruh route path dan konfigurasi dasar router.

| Task     | Description                                                                                                                                                                                                                                                                                                                       | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/app/route_names.dart`. Definisikan abstract class `AppRoutes` dengan static const fields: `splash = '/splash'`, `menu = '/menu'`, `workspace = '/workspace'`. Seluruh navigasi harus menggunakan constants ini, bukan string literal.                                                                          | ✅         | 2026-03-30 |
| TASK-002 | Update `lib/src/app/app.dart`: pada `MaterialApp`, definisikan `initialRoute: AppRoutes.splash` dan `routes: { AppRoutes.splash: (_) => const SplashPage(), AppRoutes.menu: (_) => const MainMenuPage(), AppRoutes.workspace: (_) => const SignatureWorkspacePage() }`. Gunakan `MaterialApp` biasa (bukan `MaterialApp.router`). | ✅         | 2026-03-30 |
| TASK-003 | Pastikan `MaterialApp` juga menerima `theme: AppTheme.light()`, `darkTheme: AppTheme.dark()`, `themeMode: ThemeMode.system` dari Plan 2.                                                                                                                                                                                          | ✅         | 2026-03-30 |

> **Checkpoint Gate 1**: Phase 1 selesai.
> - `dart analyze`: ✅ No issues
> - User approval: ✅ Approved

### Implementation Phase 2 — Router Integration

- GOAL-002: Mengintegrasikan router ke `MaterialApp` dan memastikan navigasi
  dasar berfungsi.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                          | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-004 | Buat placeholder widget untuk setiap route: `SplashPage` (di `lib/src/features/splash/presentation/splash_page.dart`), `MainMenuPage` (di `lib/src/features/main_menu/presentation/main_menu_page.dart`), `SignatureWorkspacePage` (di `lib/src/features/signature_workspace/presentation/signature_workspace_page.dart`). Setiap placeholder cukup menampilkan `Scaffold` dengan `Center(child: Text('NamaPage'))`. | ✅         | 2026-03-30 |
| TASK-005 | Implementasikan auto-navigation dari Splash ke Main Menu: setelah delay singkat (splash duration), lakukan `Navigator.pushReplacementNamed(context, AppRoutes.menu)`. Gunakan `pushReplacementNamed` (bukan `pushNamed`) agar splash tidak masuk back stack.                                                                                                                                                         | ✅         | 2026-03-30 |

> **Checkpoint Gate 2**: Phase 2 selesai.
> - `dart analyze`: ✅ No issues
> - User approval: ✅ Approved

### Implementation Phase 3 — Navigation Actions

- GOAL-003: Mengimplementasikan semua aksi navigasi antar-surface sesuai flow
  spec.

| Task     | Description                                                                                                                                                                                                                                             | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-006 | Implementasi navigasi Main Menu → Workspace: dari `MainMenuPage`, tombol "Buat Tanda Tangan" memanggil `Navigator.pushNamed(context, AppRoutes.workspace)`. Menggunakan `pushNamed` agar user bisa back ke Main Menu.                                   | ✅         | 2026-03-30 |
| TASK-007 | Implementasi navigasi Workspace → Main Menu (back): top app bar leading button memanggil `Navigator.pop(context)`. Pastikan back gesture Android juga berfungsi secara otomatis karena route ada di navigation stack.                                   | ✅         | 2026-03-30 |
| TASK-008 | Pastikan Help, About, Color Picker, dan Save Sheet **tidak** memiliki route sendiri — mereka akan ditampilkan sebagai `showModalBottomSheet()` atau `showDialog()` dari halaman pemanggil. Dokumentasikan keputusan ini sebagai komentar di `app.dart`. | ✅         | 2026-03-30 |

> **Checkpoint Gate 3**: Phase 3 selesai.
> - `dart analyze`: ✅ No issues
> - User approval: ✅ Approved

### Implementation Phase 4 — Orientation Lock & Edge-to-Edge

- GOAL-004: Mengkonfigurasi orientation lock portrait-only dan edge-to-edge
  handling di level sistem.

| Task     | Description                                                                                                                                                                                                                           | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-010 | Di `lib/main.dart`, sebelum `runApp`, panggil `SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])` untuk lock portrait. Pastikan `WidgetsFlutterBinding.ensureInitialized()` dipanggil sebelumnya.                 | ✅         | 2026-03-30 |
| TASK-011 | Konfigurasi edge-to-edge: panggil `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` dan set system bar colors menjadi transparan. Ini memastikan app merender di bawah status bar dan navigation bar sesuai REQ-ARC-013. | ✅         | 2026-03-30 |

> **Checkpoint Gate 4**: Phase 4 selesai.
> - `dart analyze`: ✅ No issues
> - User approval: ✅ Approved

### Implementation Phase 5 — Verifikasi Navigasi

- GOAL-005: Memastikan flow navigasi berfungsi end-to-end.

| Task     | Description                                                                                                                                                                                                            | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-011 | Buat unit test `test/app/route_names_test.dart`: verify route constants memiliki 3 paths (`/splash`, `/menu`, `/workspace`).                                                                                           | ✅         | 2026-03-30 |
| TASK-012 | Buat widget test navigasi: verify `SplashPage` auto-navigate ke `MainMenuPage` setelah delay. Verify `MainMenuPage` dapat navigate ke `SignatureWorkspacePage`. Verify back navigation dari workspace kembali ke menu. | ✅         | 2026-03-30 |
| TASK-013 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                                 | ✅         | 2026-03-30 |
| TASK-014 | Smoke test manual pada emulator: buka app → splash tampil → otomatis ke menu → tap aksi → masuk workspace → back → kembali ke menu.                                                                                    | ⏳         | pending    |

> **Checkpoint Gate 5**: Phase 5 selesai.
> - `dart analyze`: ✅ No issues
> - `flutter test`: ✅ 11/11 tests passed (6 unit + 5 widget)
> - TASK-014 (smoke test manual): ⏳ dilakukan saat emulator tersedia
> - User approval: ✅ Approved

## 3. Alternatives

- **ALT-001**: Menggunakan `go_router` (declarative routing). Tidak dipilih
  karena menambah dependency pihak ketiga yang tidak diperlukan untuk 3 route
  sederhana. Named routes bawaan Flutter sudah cukup untuk v1.
- **ALT-002**: Menggunakan `auto_route` package. Tidak dipilih karena
  menambah dependency code generation yang tidak diperlukan.
- **ALT-003**: Menjadikan Help/About/ColorPicker/SaveSheet sebagai route
  terpisah. Tidak dipilih karena spec GUD-FLW-001 merekomendasikan surface
  ringan (sheet/dialog).

## 4. Dependencies

- **DEP-001**: Plan 1 (Project Foundation) — project structure tersedia.
- **DEP-002**: Plan 2 (Theme) — untuk `MaterialApp` dengan theme.

## 5. Files

- **FILE-001**: `lib/src/app/route_names.dart` — Route path constants.
- **FILE-002**: `lib/src/app/app.dart` — `MaterialApp` dengan `routes` map.
- **FILE-003**: `lib/main.dart` — Orientation lock dan edge-to-edge setup.
- **FILE-004**: `lib/src/features/splash/presentation/splash_page.dart` —
  Placeholder.
- **FILE-005**: `lib/src/features/main_menu/presentation/main_menu_page.dart` —
  Placeholder.
- **FILE-006**: `lib/src/features/signature_workspace/presentation/signature_workspace_page.dart` — Placeholder.

## 6. Testing

- **TEST-001**: Unit test route names — 3 route constants terdefinisi.
- **TEST-002**: Widget test splash auto-navigation — navigasi ke menu setelah
  delay.
- **TEST-003**: Widget test navigasi menu → workspace → back.
- **TEST-004**: `flutter analyze` — 0 issues.
- **TEST-005**: Smoke test manual — flow Splash → Menu → Workspace → Back.

## 7. Risks & Assumptions

- **RISK-001**: Navigation behavior bawaan Flutter mungkin berbeda dari
  `go_router` patterns yang lebih umum digunakan di tutorial. Mitigasi:
  named routes adalah API stabil bawaan Flutter yang tidak memiliki
  breaking changes.
- **RISK-002**: Edge-to-edge behavior bervariasi antar versi Android. Mitigasi:
  divalidasi lebih lanjut pada Plan 13 (Integration & QA).
- **ASSUMPTION-001**: 3 route sudah cukup untuk flow inti v1.
- **ASSUMPTION-002**: Modal bottom sheet dan dialog tidak memerlukan route
  registration.

## 8. Related Specifications / Further Reading

- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §REQ-ARC-005, §REQ-ARC-013
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — §REQ-FLW-001, §REQ-FLW-002, §4.1 Surface Inventory
- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §CON-VIS-002, §REQ-VIS-007
