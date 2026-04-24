---
goal: Implementasi splash screen — tampilan awal, logo, loading indicator, dan auto-navigation ke main menu
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-31
owner: Implementation Architect
status: Completed
tags:
  - feature
  - splash
  - presentation
  - ui
---

# Introduction

![Status: Planned](https://img.shields.io/badge/status-Planned-blue)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi untuk splash screen. Splash adalah
surface pertama yang dilihat pengguna dan harus memberikan transisi singkat
sebelum auto-navigate ke main menu. Splash tidak boleh memuat CTA, permission
request, atau interaksi lain.

## 1. Requirements & Constraints

- **REQ-001**: Splash harus tampil singkat saat aplikasi dibuka dan
  mengarahkan ke main menu secara konsisten (TTD-001, AC-FLW-001).
- **REQ-002**: Startup sampai main menu tidak boleh lebih dari 3 detik pada
  perangkat referensi (PRD §7.3).
- **REQ-003**: Layout sesuai wireframe `spec-visual-direction` §4.6
  SplashPage: logo, title, subtitle, loading indicator.
- **REQ-004**: Portrait-only, responsive pada smartphone dan tablet
  (REQ-VIS-007, §4.4 Responsive Container).
- **REQ-005**: Aman terhadap safe area, system insets, dan edge-to-edge
  (REQ-ARC-013).
- **CON-001**: Splash tidak memuat onboarding, permission request, atau
  navigasi interaktif (CON-VIS-002).
- **CON-002**: Splash harus sangat ringkas — tidak ada CTA tambahan.
- **GUD-001**: Gunakan `Theme.of(context)` untuk warna dan tipografi.
- **GUD-002**: Gunakan `const` constructors di semua tempat yang memungkinkan.

## 2. Implementation Steps

### Implementation Phase 1 — Splash Widget

- GOAL-001: Membangun widget `SplashPage` sesuai wireframe spec.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Implementasi `lib/src/features/splash/presentation/splash_page.dart`. Buat `StatefulWidget` `SplashPage` dengan layout vertikal terpusat: (a) Logo aplikasi (asset image atau icon), (b) Title "Tanda Tangan Digital" menggunakan `headlineMedium` dari theme, (c) Subtitle "Buat tanda tangan dengan cepat" menggunakan `bodyLarge`, (d) `CircularProgressIndicator` atau `LinearProgressIndicator` di bagian bawah. Wrap seluruh konten dalam `SafeArea`. | ✅         | 2026-03-31 |
| TASK-002 | Styling: gunakan `Theme.of(context).colorScheme.primary` untuk warna logo/title. Background menggunakan `colorScheme.surface`. Pastikan tidak ada hardcoded hex.                                                                                                                                                                                                                                                                                            | ✅         | 2026-03-31 |
| TASK-003 | Responsive: bungkus konten dalam `ResponsiveContainer` (dari Plan 2) agar terpusat pada tablet. Pada smartphone, konten tetap full width dengan padding.                                                                                                                                                                                                                                                                                                    | ✅         | 2026-03-31 |

> **Checkpoint Gate 1**: Phase 1 selesai.
> - `dart analyze lib/src/features/splash/`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - Seluruh test di luar theme suite: ✅ 139/139 pass
> - User approval: ✅ Lanjut ke Phase 2

### Implementation Phase 2 — Auto-Navigation Logic

- GOAL-002: Mengimplementasikan auto-navigation dari splash ke main menu
  setelah delay singkat.

| Task     | Description                                                                                                                                                                                                                                                                                                   | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-004 | Di `initState()` `SplashPage`, gunakan `Future.delayed(Duration(seconds: 2))` lalu panggil `Navigator.pushReplacementNamed(context, AppRoutes.menu)`. Gunakan `pushReplacementNamed` (bukan `pushNamed`) agar splash tidak masuk back stack. Pastikan widget masih mounted sebelum navigate (`if (mounted)`). | ✅         | 2026-03-31 |
| TASK-005 | Pastikan splash delay tidak melebihi batas 3 detik startup ke menu (PRD target). Delay 2 detik memberikan margin 1 detik untuk cold start framework.                                                                                                                                                          | ✅         | 2026-03-31 |

> **Checkpoint Gate 2**: Phase 2 selesai.
> - `dart analyze lib/src/features/splash/`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass (termasuk back-stack test)
> - User approval: ✅ Lanjut ke Phase 3

### Implementation Phase 3 — Assets

- GOAL-003: Menyiapkan asset logo untuk splash screen.

| Task     | Description                                                                                                                                   | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-006 | Buat folder `assets/images/` di root project. Tambahkan logo placeholder (PNG atau SVG). Register di `pubspec.yaml` section `flutter.assets`. | ✅         | 2026-03-31 |
| TASK-007 | Jika SVG digunakan, tambahkan `flutter_svg` ke `pubspec.yaml`. Jika PNG, gunakan `Image.asset()` standar.                                     | ✅         | 2026-03-31 |

> **Checkpoint Gate 3**: Phase 3 selesai.
> - `assets/images/logo_placeholder.png`: ✅ Dibuat (144×144 PNG)
> - `pubspec.yaml`: ✅ `assets/images/` terdaftar, `flutter pub get` sukses
> - `_LogoCard`: ✅ Menggunakan `Image.asset()` dengan `errorBuilder` fallback ke Icon
> - `dart analyze lib/src/features/splash/`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - User approval: ✅ Lanjut ke Phase 4

### Implementation Phase 4 — Testing & Verifikasi

- GOAL-004: Memastikan splash berfungsi sesuai spec.

| Task     | Description                                                                                                                                                                                                                        | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-008 | Buat widget test `test/features/splash/presentation/splash_page_test.dart`: verify (a) logo widget ada, (b) title "Tanda Tangan Digital" ditampilkan, (c) loading indicator ada, (d) setelah delay, navigation ke `/menu` terjadi. | ✅         | 2026-03-31 |
| TASK-009 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                                             | ✅         | 2026-03-31 |
| TASK-010 | Smoke test manual: jalankan di emulator, verify splash tampil → auto-navigate ke menu.                                                                                                                                             | ✅         | 2026-03-31 |

> **Checkpoint Gate 4**: Phase 4 selesai.
> - `test/features/splash/presentation/splash_page_test.dart`: ✅ 4/4 pass
> - `test/app/navigation_test.dart`: ✅ 5/5 pass
> - `flutter analyze`: ✅ No issues (full project)
> - Smoke test runtime: ✅ App dijalankan di Chrome, widget tree terverifikasi sudah berada di `MainMenuPage` setelah splash
> - User approval: ✅ Phase 4 selesai

## 3. Alternatives

- **ALT-001**: Menggunakan native splash screen (`flutter_native_splash`
  package). Bisa dipertimbangkan untuk cold start, tetapi plan ini fokus pada
  Flutter-level splash yang dikontrol sepenuhnya oleh app.
- **ALT-002**: Menggunakan `AnimatedSplashScreen` package. Tidak dipilih
  karena menambah dependency untuk fitur yang sangat sederhana.

## 4. Dependencies

- **DEP-001**: Plan 2 (Theme & Design System) — `AppTheme`, `ResponsiveContainer`.
- **DEP-002**: Plan 3 (Navigation & Routing) — `AppRoutes.menu`,
  `Navigator.pushReplacementNamed`.
- **DEP-003**: Logo asset (placeholder atau final).

## 5. Files

- **FILE-001**: `lib/src/features/splash/presentation/splash_page.dart` — Widget utama.
- **FILE-002**: `assets/images/logo_placeholder.png` — Logo placeholder asset.
- **FILE-003**: `pubspec.yaml` — Updated dengan assets registration.

## 6. Testing

- **TEST-001**: Widget test — logo, title, loading indicator ada.
- **TEST-002**: Widget test — auto-navigation ke `/menu` setelah delay.
- **TEST-003**: `flutter analyze` — 0 issues.
- **TEST-004**: Smoke test manual — visual dan navigation flow.

## 7. Risks & Assumptions

- **RISK-001**: Delay timing mungkin perlu di-tune berdasarkan cold start
  performance device kelas menengah. Mitigasi: adjustable delay constant.
- **ASSUMPTION-001**: Logo final akan tersedia sebelum fase coding. Jika
  belum, gunakan `Placeholder()` widget.
- **ASSUMPTION-002**: Splash tidak memerlukan Cubit karena tidak ada state
  management yang kompleks — hanya timer + navigation.

## 8. Related Specifications / Further Reading

- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 SplashPage wireframe, §4.4 Responsive Container Contract
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — §AC-FLW-001
- [PRD Migrasi Kotlin ke Flutter](../docs/prd-draft-migrasi-kotlin-ke-flutter.md) — §7.3 Startup time target
- [Mockup Splash Screen](../docs/mockups/splash_screen_revised/code.html) — Visual reference
