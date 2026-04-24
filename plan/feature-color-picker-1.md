---
goal: Implementasi ColorPickerSheet — grid 22 warna preset, seleksi warna, integrasi dengan WorkspaceCubit
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-29
owner: Implementation Architect
status: Completed
tags:
  - feature
  - color-picker
  - presentation
  - ui
  - sheet
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi `ColorPickerSheet`, modal bottom
sheet yang menampilkan grid 22 warna preset sesuai baseline existing
(`Konstans.INT_KODE_WARNA`). Pengguna memilih satu warna dari grid; warna baru
hanya berlaku untuk stroke berikutnya dan tidak mengubah stroke yang sudah ada.

## 1. Requirements & Constraints

- **REQ-001**: Jumlah dan urutan warna preset pada v1 harus mengikuti baseline
  existing (REQ-CAN-014, §4.2 Color Contract).
- **REQ-002**: Pilihan aktif harus terlihat jelas secara visual (wireframe
  catatan ColorPickerSheet).
- **REQ-003**: Warna baru hanya berlaku untuk stroke berikutnya (CON-CAN-001).
- **REQ-004**: Grid harus memuat seluruh 22 preset warna (wireframe catatan).
- **REQ-005**: Sheet tampil via `showModalBottomSheet` sesuai GUD-FLW-001.
- **REQ-006**: Tablet portrait — lebar sheet terkontrol, tidak membentang
  penuh (§4.3 Responsive Surface Contract).
- **CON-001**: Custom color picker out of scope untuk v1 (§4.2 Color Contract).
- **CON-002**: Button "Ganti Warna" selalu aktif di semua state
  (wireframe catatan).
- **GUD-001**: Gunakan `Theme.of(context)` untuk styling sheet.
- **GUD-002**: Gunakan `const` constructors di semua tempat yang memungkinkan.
- **PAT-001**: Data 22 warna preset sudah ada di `ColorPresetCatalog` dari
  Plan 4 (domain layer).

## 2. Implementation Steps

### Implementation Phase 1 — ColorPickerSheet Widget

- GOAL-001: Membangun sheet widget dengan header, grid warna, dan tombol tutup.

| Task     | Description                                                                                                                                                                                                                                               | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/signature_workspace/presentation/widgets/color_picker_sheet.dart`. Implementasi `StatelessWidget` `ColorPickerSheet`. Parameter: `Color currentColor` (warna aktif saat ini), `ValueChanged<Color> onColorSelected` callback. | ✅         | 2026-03-31 |
| TASK-002 | Layout sheet: `Padding` → `Column` → (a) Title "Pilih Warna" menggunakan `titleLarge`, (b) Subtitle "Warna baru berlaku untuk goresan berikutnya" menggunakan `bodySmall`, (c) Grid warna, (d) `TextButton` "Tutup" di kanan bawah.                       | ✅         | 2026-03-31 |
| TASK-003 | Wrap sheet content dalam `ConstrainedBox(maxWidth: 560)` dan `Center` agar pada tablet portrait tidak terlalu lebar. Jika menggunakan `showModalBottomSheet`, set `constraints: BoxConstraints(maxWidth: 560)` pada builder.                              | ✅         | 2026-03-31 |

### Implementation Phase 2 — Color Grid

- GOAL-002: Mengimplementasikan grid 22 warna preset dengan indikator seleksi.

| Task     | Description                                                                                                                                                                                          | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-004 | Ambil daftar 22 warna dari `ColorPresetCatalog.presets` (Plan 4). Jika belum tersedia, hardcode sementara list `List<Color>` dari spec.                                                              | ✅         | 2026-03-31 |
| TASK-005 | Implementasi grid menggunakan `Wrap` atau `GridView.count(crossAxisCount: 6)` (6 kolom sesuai wireframe layout). Setiap item berupa `_ColorCircle` widget.                                           | ✅         | 2026-03-31 |
| TASK-006 | Buat widget `_ColorCircle`. Layout: `InkWell` → `Container` dengan `CircleAvatar` atau `DecoratedBox` berukuran 40x40 logical pixels, warna sesuai preset. Tap target minimal 48x48 (aksesibilitas). | ✅         | 2026-03-31 |
| TASK-007 | Indikator warna aktif: jika `color == currentColor`, tampilkan border tebal menggunakan `colorScheme.primary` (2-3dp) atau ikon check di tengah lingkaran.                                           | ✅         | 2026-03-31 |
| TASK-008 | onTap `_ColorCircle`: panggil `onColorSelected(color)` kemudian `Navigator.pop(context)` untuk menutup sheet.                                                                                        | ✅         | 2026-03-31 |

### Implementation Phase 3 — Integrasi dengan WorkspaceCubit

- GOAL-003: Menghubungkan color picker ke workspace state management.

| Task     | Description                                                                                                                                                                                             | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-009 | Di `_ActionRow` (Plan 9, TASK-028), update onPressed "Ganti Warna": `showModalBottomSheet` → `ColorPickerSheet(currentColor: state.activeColor, onColorSelected: (color) => cubit.changeColor(color))`. | ✅         | 2026-03-31 |
| TASK-010 | Pastikan setelah pemilihan warna, sheet otomatis tertutup dan stroke berikutnya menggunakan warna baru. Verify via cubit state.                                                                         | ✅         | 2026-03-31 |

### Implementation Phase 4 — Testing & Verifikasi

- GOAL-004: Memastikan color picker berfungsi sesuai spec.

| Task     | Description                                                                                                                                                                                                                                | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-011 | Buat widget test `test/features/signature_workspace/presentation/widgets/color_picker_sheet_test.dart`: verify (a) title "Pilih Warna" ada, (b) subtitle ada, (c) 22 color circles ada, (d) warna aktif memiliki indikator visual berbeda. | ✅         | 2026-03-31 |
| TASK-012 | Widget test: tap pada warna merah → `onColorSelected` dipanggil dengan warna merah.                                                                                                                                                        | ✅         | 2026-03-31 |
| TASK-013 | Integration test (opsional): dari workspace, tap "Ganti Warna" → sheet muncul → pilih warna → sheet tertutup → gambar stroke → stroke menggunakan warna baru.                                                                              | ✅         | 2026-03-31 |
| TASK-014 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                                                     | ✅         | 2026-03-31 |

## 3. Alternatives

- **ALT-001**: Menggunakan `flutter_colorpicker` package. Tidak dipilih karena
  v1 hanya butuh preset grid, bukan full color wheel.
- **ALT-002**: Menggunakan `Dialog` alih-alih `ModalBottomSheet`. Tidak dipilih
  karena spec mengarahkan ke sheet (GUD-FLW-001) dan konsisten dengan surface
  lain (Save, Help, About).

## 4. Dependencies

- **DEP-001**: Plan 4 (Domain Core Layer) — `ColorPresetCatalog` (22 warna).
- **DEP-002**: Plan 9 (Signature Workspace) — `WorkspaceCubit.changeColor()`,
  `_ActionRow` button "Ganti Warna".
- **DEP-003**: Plan 2 (Theme & Design System) — design tokens untuk styling.

## 5. Files

- **FILE-001**: `lib/src/features/signature_workspace/presentation/widgets/color_picker_sheet.dart` — Sheet widget.
- **FILE-002**: `lib/src/features/signature_workspace/presentation/widgets/action_row.dart` — Update integrasi (Plan 9 file).
- **FILE-003**: `test/features/signature_workspace/presentation/widgets/color_picker_sheet_test.dart` — Widget tests.

## 6. Testing

- **TEST-001**: Widget test — 22 color circles ditampilkan.
- **TEST-002**: Widget test — indikator warna aktif terlihat.
- **TEST-003**: Widget test — tap warna memicu callback.
- **TEST-004**: `flutter analyze` — 0 issues.

## 7. Risks & Assumptions

- **RISK-001**: Jika `ColorPresetCatalog` dari Plan 4 belum tersedia, perlu
  hardcode sementara. Mitigasi: wrap dalam konstanta yang mudah diganti.
- **ASSUMPTION-001**: 22 warna tersedia dalam 6-kolom grid (4 baris penuh +
  1 baris 4 item) — cukup kompak untuk smartphone portrait.
- **ASSUMPTION-002**: Sheet otomatis tertutup setelah pemilihan warna
  (single-tap select + dismiss).

## 8. Related Specifications / Further Reading

- [Spec Design Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md) — §4.2 Color Contract, REQ-CAN-014, CON-CAN-001
- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 ColorPickerSheet wireframe
- [Plan Domain Core Layer](feature-domain-core-layer-1.md) — ColorPresetCatalog
