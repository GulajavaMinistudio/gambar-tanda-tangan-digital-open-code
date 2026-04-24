---
goal: Implementasi HelpSheet dan AboutSheet — surface informasi sekunder diakses dari main menu
version: 1.0
date_created: 2026-03-28
last_updated: 2026-04-01
owner: Implementation Architect
status: Completed
tags:
  - feature
  - help
  - about
  - presentation
  - ui
  - sheet
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-green)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi dua surface informasi sekunder:
`HelpSheet` (cara pakai singkat 4 langkah) dan `AboutSheet` (identitas
aplikasi, versi, deskripsi singkat). Keduanya diakses dari tombol pada Support
Card di `MainMenuPage` dan ditampilkan sebagai modal bottom sheet.

## 1. Requirements & Constraints

- **REQ-001**: Help dan About harus dapat diakses dari main menu tanpa
  memengaruhi workspace state (REQ-FLW-007, AC-FLW-009).
- **REQ-002**: Help dan About tampil lebih ringan dari workspace — jelas
  terbaca sebagai surface informasi sekunder (REQ-VIS-011).
- **REQ-003**: Tidak boleh ada CTA yang memindahkan flow utama tanpa niat
  pengguna (wireframe catatan AboutSheet).
- **REQ-004**: Jika konten help bertambah, surface boleh scroll vertikal
  (wireframe catatan HelpSheet).
- **REQ-005**: Tablet portrait — lebar sheet terkontrol, tidak membentang
  penuh (GUD-FLW-003).
- **CON-001**: Surface help dan about menggunakan `showModalBottomSheet`
  (GUD-FLW-001).
- **GUD-001**: Gunakan `Theme.of(context)` untuk warna dan tipografi.
- **GUD-002**: Gunakan `const` constructors di semua tempat yang memungkinkan.

## 2. Implementation Steps

### Implementation Phase 1 — HelpSheet Widget

- GOAL-001: Membangun sheet bantuan dengan 4 langkah cara pakai.

| Task     | Description                                                                                                                                                                                                                               | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/help/presentation/help_sheet.dart`. Implementasi `StatelessWidget` `HelpSheet`.                                                                                                                               | ✅         | 2026-04-01 |
| TASK-002 | Layout: `Padding` → `Column` → (a) Title "Bantuan" menggunakan `titleLarge`, (b) Subtitle "Cara memakai aplikasi" menggunakan `bodySmall`, (c) 4 langkah sebagai numbered list, (d) `TextButton` "Tutup" di kanan bawah.                  | ✅         | 2026-04-01 |
| TASK-003 | 4 langkah: (1) "Buka workspace", (2) "Gambar tanda tangan", (3) "Pilih warna jika perlu", (4) "Simpan sebagai JPG atau PNG". Gunakan `ListTile` dengan `leading` berupa `CircleAvatar` berisi angka, atau `Text` dengan numbering manual. | ✅         | 2026-04-01 |
| TASK-004 | Wrap konten dalam `SingleChildScrollView` untuk mengantisipasi konten bertambah di masa depan (REQ-004).                                                                                                                                  | ✅         | 2026-04-01 |
| TASK-005 | Wrap sheet content dalam `ConstrainedBox(maxWidth: 560)` agar tablet portrait tidak terlalu lebar.                                                                                                                                        | ✅         | 2026-04-01 |

> **Checkpoint Gate 1**: Phase 1 selesai.
> - `dart analyze`: ✅ No issues (0 warnings, 0 errors)
> - `flutter test`: ✅ 245 pass, 5 pre-existing failures (google_fonts async — known issue, bukan dari HelpSheet)
> - User approval: ⏳ Menunggu konfirmasi lanjut ke Phase 2

### Implementation Phase 2 — AboutSheet Widget

- GOAL-002: Membangun sheet tentang aplikasi.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                     | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-006 | Buat file `lib/src/features/about/presentation/about_sheet.dart`. Implementasi `StatelessWidget` `AboutSheet`.                                                                                                                                                                                                                                                                                                  | ✅         | 2026-04-01 |
| TASK-007 | Layout: `Padding` → `Column` → (a) Title "Tentang Aplikasi" menggunakan `titleLarge`, (b) Nama aplikasi "Tanda Tangan Digital" menggunakan `bodyLarge`, (c) Versi aplikasi (hardcode "v1.0.0" atau baca dari package info), (d) Deskripsi singkat "Aplikasi utilitas untuk membuat tanda tangan digital dengan cepat dan ringan", (e) Identitas pengembang (opsional), (f) `TextButton` "Tutup" di kanan bawah. | ✅         | 2026-04-01 |
| TASK-008 | Informasi versi: bisa menggunakan `package_info_plus` untuk baca versi dinamis. Untuk v1, hardcode juga dapat diterima — pilih pendekatan paling sederhana.                                                                                                                                                                                                                                                     | ✅         | 2026-04-01 |
| TASK-009 | Wrap sheet content dalam `ConstrainedBox(maxWidth: 560)` agar tablet portrait tidak terlalu lebar.                                                                                                                                                                                                                                                                                                              | ✅         | 2026-04-01 |

> **Checkpoint Gate 2**: Phase 2 selesai.
> - `dart analyze`: ✅ No issues (0 warnings, 0 errors)
> - `flutter test`: ✅ 245 pass, 5 pre-existing failures (identik dengan Phase 1 — bukan dari AboutSheet)
> - User approval: ⏳ Menunggu konfirmasi lanjut ke Phase 3

### Implementation Phase 3 — Integrasi dengan MainMenuPage

- GOAL-003: Menghubungkan tombol Support Card ke sheet yang sudah dibuat.

| Task     | Description                                                                                                                                              | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-010 | Di `MainMenuPage` (Plan 8, TASK-009), update onPressed "Lihat Bantuan": `showModalBottomSheet(context: context, builder: (_) => const HelpSheet())`.     | ✅         | 2026-04-01 |
| TASK-011 | Di `MainMenuPage` (Plan 8, TASK-009), update onPressed "Tentang Aplikasi": `showModalBottomSheet(context: context, builder: (_) => const AboutSheet())`. | ✅         | 2026-04-01 |
| TASK-012 | Remove stub SnackBar placeholder yang dipasang di Plan 8 TASK-009.                                                                                       | ✅         | 2026-04-01 |

> **Checkpoint Gate 3**: Phase 3 selesai.
> - `dart analyze`: ✅ No issues (`main_menu`, `help`, `about` — 0 warnings, 0 errors)
> - `flutter test` main_menu: ✅ 7/7 pass (termasuk 2 test sheet baru menggantikan stub)
> - `flutter test` full suite: ✅ 245 pass, 5 pre-existing failures (identik dengan baseline)
> - User approval: ⏳ Menunggu konfirmasi lanjut ke Phase 4

### Implementation Phase 4 — Testing & Verifikasi

- GOAL-004: Memastikan Help dan About berfungsi sesuai spec.

| Task     | Description                                                                                                                                                                                    | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-013 | Buat widget test `test/features/help/presentation/help_sheet_test.dart`: verify (a) title "Bantuan" ada, (b) 4 langkah ditampilkan, (c) button "Tutup" ada dan tappable.                       | ✅         | 2026-04-01 |
| TASK-014 | Buat widget test `test/features/about/presentation/about_sheet_test.dart`: verify (a) title "Tentang Aplikasi" ada, (b) nama aplikasi ada, (c) versi ada, (d) button "Tutup" ada dan tappable. | ✅         | 2026-04-01 |
| TASK-015 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                         | ✅         | 2026-04-01 |
| TASK-016 | Smoke test manual: dari main menu, tap "Lihat Bantuan" → sheet muncul → konten benar → tap Tutup. Tap "Tentang Aplikasi" → sheet muncul → konten benar → tap Tutup.                            | ✅         | 2026-04-01 |

> **Checkpoint Gate 4**: Phase 4 selesai — semua task otomatis dan manual terpenuhi.
> - `dart analyze`: ✅ No issues — full project (0 warnings, 0 errors)
> - `flutter test` help + about: ✅ 15/15 pass (9 HelpSheet + 6 AboutSheet)
> - `flutter test` full suite: ✅ 260 pass (+15 dari baseline), 5 pre-existing failures identik
> - TASK-016 Smoke test manual: ✅ Verified di emulator — AboutSheet & HelpSheet tampil benar, tombol Tutup berfungsi

## 3. Alternatives

- **ALT-001**: Menggunakan `AlertDialog` alih-alih `ModalBottomSheet`. Tidak
  dipilih karena spec mengarahkan ke sheet (GUD-FLW-001) dan konsisten dengan
  surface lain.
- **ALT-002**: Menggunakan `AboutDialog` bawaan Flutter. Tidak dipilih karena
  terlalu generik dan kurang kontrol styling.
- **ALT-003**: Menampilkan help sebagai halaman terpisah (push route). Tidak
  dipilih karena spec mengkategorikannya sebagai surface informasi sekunder
  yang ringan.

## 4. Dependencies

- **DEP-001**: Plan 8 (Main Menu) — `MainMenuPage` Support Card buttons.
- **DEP-002**: Plan 2 (Theme & Design System) — design tokens untuk styling.

## 5. Files

- **FILE-001**: `lib/src/features/help/presentation/help_sheet.dart` — Help sheet.
- **FILE-002**: `lib/src/features/about/presentation/about_sheet.dart` — About sheet.
- **FILE-003**: `lib/src/features/main_menu/presentation/main_menu_page.dart` — Update integrasi (remove stubs).
- **FILE-004**: `test/features/help/presentation/help_sheet_test.dart` — Help widget tests.
- **FILE-005**: `test/features/about/presentation/about_sheet_test.dart` — About widget tests.

## 6. Testing

- **TEST-001**: Widget test — HelpSheet 4 langkah ditampilkan.
- **TEST-002**: Widget test — AboutSheet info lengkap ditampilkan.
- **TEST-003**: Widget test — tombol Tutup berfungsi.
- **TEST-004**: `flutter analyze` — 0 issues.
- **TEST-005**: Smoke test manual — akses dari main menu dan konten benar.

## 7. Risks & Assumptions

- **RISK-001**: Konten help mungkin berubah setelah review UX. Mitigasi:
  deskripsi langkah ditempatkan dalam konstanta yang mudah diupdate.
- **ASSUMPTION-001**: Versi aplikasi di-hardcode sebagai "v1.0.0" pada v1.
  Jika berubah, bisa diupdate ke `package_info_plus`.
- **ASSUMPTION-002**: Identitas pengembang bersifat opsional dan bisa
  ditambahkan kemudian.

## 8. Related Specifications / Further Reading

- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 HelpSheet wireframe, §4.6 AboutSheet wireframe
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — REQ-FLW-007, AC-FLW-009, §4.1 Surface Inventory
- [Plan Main Menu](feature-main-menu-1.md) — Support Card integration
