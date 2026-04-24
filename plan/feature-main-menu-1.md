---
goal: Implementasi MainMenuPage — hero card, primary CTA, support cards, navigasi ke workspace/help/about
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-31
owner: Implementation Architect
status: Completed
tags:
  - feature
  - main-menu
  - presentation
  - ui
  - navigation
---

# Introduction

![Status: Planned](https://img.shields.io/badge/status-Planned-blue)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi `MainMenuPage`, hub utama aplikasi
yang menghubungkan pengguna ke workspace, help, dan about. Layout mengikuti
wireframe spec §4.6 MainMenuPage: Top App Bar, Hero Card, Primary Action Card,
dan Support Card. Tablet portrait tetap satu kolom terpusat.

## 1. Requirements & Constraints

- **REQ-001**: Main menu harus menjadi hub utama dengan satu hero area dan
  entry actions yang mudah dipindai (REQ-VIS-003, REQ-FLW-002).
- **REQ-002**: CTA "Mulai" harus paling dominan secara visual dan terlihat
  pada first fold smartphone portrait (wireframe catatan).
- **REQ-003**: Support actions (Bantuan, Tentang Aplikasi) harus tersedia dari
  main menu tanpa memengaruhi workspace state (REQ-FLW-007, AC-FLW-009).
- **REQ-004**: Portrait-only, tablet tetap satu kolom terpusat dengan max width
  ~720dp (REQ-VIS-007, REQ-VIS-008, §4.4 Responsive Container).
- **REQ-005**: SafeArea, edge-to-edge, system insets aman (REQ-ARC-013,
  AC-FLW-012).
- **REQ-006**: Continuity cue — hero ilustratif, entry action berbasis card,
  affordance aksi utama mudah ditemukan (REQ-VIS-010).
- **CON-001**: Main menu tidak boleh melakukan permission request (REQ-FLW-003).
- **CON-002**: Navigasi ke workspace menggunakan `Navigator.pushNamed` agar menu tetap
  di back stack.
- **GUD-001**: Gunakan `Theme.of(context)` untuk warna dan tipografi.
- **GUD-002**: Gunakan `const` constructors di semua tempat yang memungkinkan.
- **PAT-001**: Karena main menu tidak memiliki state kompleks, gunakan
  `StatelessWidget` (atau `StatefulWidget` minimal jika perlu lifecycle).

## 2. Implementation Steps

### Implementation Phase 1 — Scaffold & App Bar

- GOAL-001: Membangun kerangka dasar halaman MainMenuPage.

| Task     | Description                                                                                                                                                                                                                                                                     | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/main_menu/presentation/main_menu_page.dart`. Implementasi `StatelessWidget` `MainMenuPage` dengan `Scaffold` dan `AppBar` berisi title "Tanda Tangan Digital". Wrap body dalam `SafeArea` dan `ResponsiveContainer` (dari Plan 2, max width 720dp). | ✅         | 2026-03-31 |
| TASK-002 | Body menggunakan `SingleChildScrollView` → `Padding` → `Column(crossAxisAlignment: start)` untuk memastikan konten scrollable jika layar kecil dan keyboard tidak berpengaruh.                                                                                                  | ✅         | 2026-03-31 |

### Implementation Phase 2 — Hero Card

- GOAL-002: Mengimplementasikan hero card di bagian atas sebagai visual anchor.

| Task     | Description                                                                                                                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-003 | Buat widget `_HeroCard` (private class di file yang sama atau file terpisah `main_menu_hero_card.dart`). Layout: `Card` berisi `Column` dengan (a) ilustrasi/ikon pena atau signature cue, (b) Title "Tanda Tangan Digital" menggunakan `headlineMedium`, (c) Subtitle "Buat tanda tangan dengan cepat dan ringan" menggunakan `bodyLarge`. | ✅         | 2026-03-31 |
| TASK-004 | Styling: background card menggunakan `colorScheme.primaryContainer`, teks menggunakan `colorScheme.onPrimaryContainer`. Ilustrasi menggunakan `Icon` atau asset image. Radius dan elevation mengikuti design token dari Plan 2.                                                                                                             | ✅         | 2026-03-31 |

### Implementation Phase 3 — Primary Action Card

- GOAL-003: Mengimplementasikan card "Buat Tanda Tangan" dengan CTA dominan.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-005 | Buat widget `_PrimaryActionCard`. Layout: `Card` berisi `Padding` → `Column` dengan (a) Title "Buat Tanda Tangan" menggunakan `titleLarge`, (b) Subtitle "Mulai menggambar di workspace" menggunakan `bodyMedium`, (c) `FilledButton` atau `ElevatedButton` bertuliskan "Mulai" di kanan bawah card menggunakan `Align(alignment: Alignment.centerRight)`. | ✅         | 2026-03-31 |
| TASK-006 | Navigasi: onPressed button "Mulai" memanggil `Navigator.pushNamed(context, AppRoutes.workspace)`. Gunakan `pushNamed` (bukan `pushReplacementNamed`) agar main menu tetap di back stack.                                                                                                                                                                   | ✅         | 2026-03-31 |
| TASK-007 | Pastikan button "Mulai" memiliki tap target minimal 48x48 logical pixels (aksesibilitas). Gunakan `FilledButton` dari Material 3 agar secara visual paling dominan.                                                                                                                                                                                        | ✅         | 2026-03-31 |

### Implementation Phase 4 — Support Card (Bantuan & Tentang)

- GOAL-004: Mengimplementasikan support card untuk akses Help dan About.

| Task     | Description                                                                                                                                                                                                                                                                                                        | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-008 | Buat widget `_SupportCard`. Layout: `Card` berisi `Padding` → `Column` dengan (a) Title "Bantuan" menggunakan `titleMedium`, (b) Subtitle "Cara pakai singkat" menggunakan `bodySmall`, (c) Row berisi dua `OutlinedButton` — "Lihat Bantuan" dan "Tentang Aplikasi".                                              | ✅         | 2026-03-31 |
| TASK-009 | "Lihat Bantuan" onPressed: tampilkan `HelpSheet` via `showModalBottomSheet`. "Tentang Aplikasi" onPressed: tampilkan `AboutSheet` via `showModalBottomSheet`. Sementara kosongkan callback jika Plan 12 belum diimplementasi — gunakan placeholder `ScaffoldMessenger.of(context).showSnackBar(...)` sebagai stub. | ✅         | 2026-03-31 |
| TASK-010 | Pastikan support buttons memiliki visual prominence lebih rendah dari CTA "Mulai" — gunakan `OutlinedButton` atau `TextButton`, bukan `FilledButton`.                                                                                                                                                              | ✅         | 2026-03-31 |

### Implementation Phase 5 — Spacing & Visual Polish

- GOAL-005: Memastikan visual sesuai design token dan wireframe.

| Task     | Description                                                                                                                                                    | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-011 | Atur spacing antar card menggunakan `SizedBox(height: AppSpacing.lg)` (atau token spacing sesuai Plan 2). Padding horizontal body menggunakan `AppSpacing.md`. | ✅         | 2026-03-31 |
| TASK-012 | Pastikan Hero Card → Primary Action Card → Support Card tersusun secara vertikal sesuai wireframe. Tidak ada card yang overlap atau terlalu rapat.             | ✅         | 2026-03-31 |

### Implementation Phase 6 — Testing & Verifikasi

- GOAL-006: Memastikan MainMenuPage berfungsi sesuai spec.

| Task     | Description                                                                                                                                                                                                                                                                             | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-013 | Buat widget test `test/features/main_menu/presentation/main_menu_page_test.dart`: verify (a) App bar title "Tanda Tangan Digital" ada, (b) Hero card berisi title dan subtitle, (c) Button "Mulai" ada dan tappable, (d) Button "Lihat Bantuan" ada, (e) Button "Tentang Aplikasi" ada. | ✅         | 2026-03-31 |
| TASK-014 | Widget test: verify tap pada "Mulai" memicu navigasi ke `/workspace`. Mock `NavigatorObserver` menggunakan `mocktail` untuk memverifikasi `pushNamed` dipanggil.                                                                                                                        | ✅         | 2026-03-31 |
| TASK-015 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                                                                                                  | ✅         | 2026-03-31 |
| TASK-016 | Smoke test manual: jalankan di emulator, verify main menu tampil dengan benar, CTA "Mulai" berfungsi navigasi ke workspace.                                                                                                                                                             | ✅         | 2026-03-31 |

## 3. Alternatives

- **ALT-001**: Menggunakan `ListView` sebagai pengganti
  `SingleChildScrollView` + `Column`. Tidak dipilih karena jumlah item tetap
  (3 card) dan tidak perlu lazy loading.
- **ALT-002**: Memisahkan Bantuan dan Tentang ke card masing-masing. Tidak
  dipilih karena wireframe menggabungkannya dalam satu Support Card.
- **ALT-003**: Menggunakan `NavigationDrawer` atau tab untuk akses menu.
  Tidak dipilih karena tidak sesuai dengan desain hub sederhana.

## 4. Dependencies

- **DEP-001**: Plan 2 (Theme & Design System) — `AppTheme`, `AppSpacing`,
  `ResponsiveContainer`, design tokens.
- **DEP-002**: Plan 3 (Navigation & Routing) — `AppRoutes.workspace`,
  `Navigator.pushNamed`.
- **DEP-003**: Plan 12 (Help & About Surfaces) — `HelpSheet`, `AboutSheet`
  (stub callback sampai Plan 12 selesai).

## 5. Files

- **FILE-001**: `lib/src/features/main_menu/presentation/main_menu_page.dart` —
  Widget utama dan sub-widgets (Hero, Primary Action, Support cards).
- **FILE-002**: `test/features/main_menu/presentation/main_menu_page_test.dart` —
  Widget tests.

## 6. Testing

- **TEST-001**: Widget test — semua card dan button ada.
- **TEST-002**: Widget test — navigasi ke workspace saat tap "Mulai".
- **TEST-003**: Widget test — button "Lihat Bantuan" dan "Tentang Aplikasi"
  tappable.
- **TEST-004**: `flutter analyze` — 0 issues.
- **TEST-005**: Smoke test manual — visual dan navigation flow.

## 7. Risks & Assumptions

- **RISK-001**: Ilustrasi hero belum tersedia pada fase coding awal. Mitigasi:
  gunakan `Icon(Icons.draw)` atau `Placeholder()` sementara.
- **RISK-002**: Jika Plan 12 belum selesai, tombol Bantuan dan Tentang hanya
  menampilkan stub SnackBar. Mitigasi: placeholder callback yang jelas.
- **ASSUMPTION-001**: Wireframe menunjukkan satu Support Card berisi dua button.
  Jika desain final berubah menjadi card terpisah, task TASK-008 dan TASK-010
  perlu direvisi.
- **ASSUMPTION-002**: `ResponsiveContainer` dari Plan 2 sudah tersedia saat
  Plan 8 diimplementasi.

## 8. Related Specifications / Further Reading

- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 MainMenuPage wireframe, §4.4 Responsive Container Contract
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — REQ-FLW-002, AC-FLW-002, AC-FLW-009, §4.1 Surface Inventory
- [PRD Migrasi Kotlin ke Flutter](../docs/prd-draft-migrasi-kotlin-ke-flutter.md) — Hub utama requirement
