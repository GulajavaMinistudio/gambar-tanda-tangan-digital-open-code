---
goal: Implementasi SaveSignatureSheet — form nama file, pilihan format, canvas capture, export pipeline, dismiss rules
version: 1.0
date_created: 2026-03-28
last_updated: 2026-04-01
owner: Implementation Architect
status: Completed
tags:
  - feature
  - save
  - export
  - presentation
  - sheet
  - pipeline
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi `SaveSignatureSheet`, modal bottom
sheet yang menampilkan form simpan (nama file + pilihan format JPG/PNG), yang
kemudian memicu pipeline simpan melalui `SaveSignatureUseCase`. Proses canvas
capture dilakukan secara tidak langsung melalui adapter `ImageExporterImpl`
yang membaca `RepaintBoundary` workspace. Plan ini juga mencakup dismiss rules:
sheet tidak boleh ditutup saat status `saving`.

## 1. Requirements & Constraints

- **REQ-001**: Form hanya memuat nama file dan pilihan format
  (§4.3 Save Form Contract).
- **REQ-002**: Nama file wajib diisi, tidak boleh hanya whitespace
  (AC-CAN-005).
- **REQ-003**: Format default JPG, pilihan JPG dan PNG
  (§4.3 Save Form Contract).
- **REQ-004**: JPG → latar putih solid; PNG → latar transparan
  (REQ-CAN-006, REQ-CAN-007, §4.5 Export Contract).
- **REQ-005**: Permission diminta saat user eksekusi simpan, bukan sebelumnya
  (REQ-FLW-004, AC-FLW-006).
- **REQ-006**: Canvas capture menggunakan `RepaintBoundary` → `toImage` →
  `byteData` (GUD-CAN-001).
- **REQ-007**: Saat `saving`, swipe-down, tap-outside, dan dismiss
  non-eksplisit harus dinonaktifkan (wireframe catatan SaveSignatureSheet).
- **REQ-008**: Save sukses: canvas tetap ada, feedback sukses (REQ-CAN-012,
  AC-CAN-009).
- **REQ-009**: Save gagal: canvas tetap ada, feedback gagal (REQ-CAN-013,
  AC-CAN-010).
- **REQ-010**: Tablet portrait — lebar form dibatasi ~560dp
  (§4.3 Responsive Surface).
- **REQ-011**: CTA "Simpan" paling dominan, "Batal" sekunder (wireframe).
- **CON-001**: Export tidak boleh menambahkan margin buatan (CON-CAN-002).
- **GUD-001**: Resolusi export = ukuran render × device pixel ratio
  (GUD-CAN-001).
- **GUD-002**: Feedback sukses sebaiknya menyebut nama file final atau format
  (GUD-CAN-002).

## 2. Implementation Steps

### Implementation Phase 1 — SaveSignatureSheet Widget & Form

- GOAL-001: Membangun sheet widget dengan form nama file dan format selector.

| Task     | Description                                                                                                                                                                                                                                                                      | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart`. Implementasi `StatefulWidget` `SaveSignatureSheet`. Parameter final: `WorkspaceCubit cubit` dan `SaveSignatureUseCase saveUseCase`.                                             | ✅         | 2026-03-31 |
| TASK-002 | Layout sheet: `Padding` → `Column` → (a) Title "Simpan Tanda Tangan" menggunakan `titleLarge`, (b) Subtitle "Simpan hasil ke perangkat Android Anda" menggunakan `bodySmall`, (c) `TextFormField` untuk nama file dengan label "Nama file", (d) Format selector, (e) Button row. | ✅         | 2026-03-31 |
| TASK-003 | TextFormField: validator — trim input, reject jika kosong. Gunakan `TextEditingController` dan `FocusNode`. AutovalidateMode: `onUserInteraction`.                                                                                                                               | ✅         | 2026-03-31 |
| TASK-004 | Format selector: gunakan `RadioGroup<ExportFormat>` dengan dua `RadioListTile<ExportFormat>` — (a) `ExportFormat.jpg` label "JPG — latar putih", (b) `ExportFormat.png` label "PNG — latar transparan". Default: `ExportFormat.jpg`. State lokal `_selectedFormat`.              | ✅         | 2026-03-31 |
| TASK-005 | Button row: `Row(mainAxisAlignment: end)` → `TextButton` "Batal" + `FilledButton` "Simpan". "Batal" → `Navigator.pop(context)` + `cubit.closeSaveDialog()`. "Simpan" → trigger save pipeline.                                                                                    | ✅         | 2026-03-31 |
| TASK-006 | Wrap sheet content dalam `ConstrainedBox(maxWidth: 560)` agar tablet portrait tidak terlalu lebar.                                                                                                                                                                               | ✅         | 2026-03-31 |

### Implementation Phase 2 — Dismiss Rules

- GOAL-002: Mengimplementasikan aturan dismiss sheet saat saving.

| Task     | Description                                                                                                                                                                             | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-007 | Buka `showModalBottomSheet` secara non-dismissible (`isDismissible: false`, `enableDrag: false`) dan gunakan `PopScope` di dalam sheet untuk meng-intercept back gesture saat `saving`. | ✅         | 2026-03-31 |
| TASK-008 | Track saving state di sheet: saat `_isSaving == true`, disable tombol "Batal", tombol "Simpan", dan field input agar pengguna tidak dapat mengubah state selama proses simpan berjalan. | ✅         | 2026-03-31 |
| TASK-009 | Setelah hasil terminal diterima (`saveSuccess` atau `saveFailure`), sheet ditutup dan feedback ditampilkan melalui inline status region pada workspace.                                 | ✅         | 2026-03-31 |

### Implementation Phase 3 — Canvas Capture

- GOAL-003: Mengimplementasikan capture canvas dari `RepaintBoundary`.

| Task     | Description                                                                                                                                                                                                                                                                      | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-010 | Buat utility function `captureCanvas(GlobalKey key, ExportFormat format, double pixelRatio) → Future<Uint8List?>` di file `lib/src/features/signature_workspace/presentation/utils/canvas_capture.dart`.                                                                         | ✅         | 2026-03-31 |
| TASK-011 | Implementasi: `RenderRepaintBoundary boundary = key.currentContext.findRenderObject()`. `ui.Image image = await boundary.toImage(pixelRatio: pixelRatio)`. `ByteData byteData = await image.toByteData(format: ui.ImageByteFormat.png)`. Return `byteData.buffer.asUint8List()`. | ✅         | 2026-03-31 |
| TASK-012 | Untuk JPG export: capture sebagai PNG terlebih dahulu, lalu composite dengan background putih menggunakan `Canvas` + `Paint` + `drawImage`. Encode ke JPG. Alternatif: gunakan `image` package untuk konversi PNG→JPG dengan white background.                                   | ✅         | 2026-03-31 |
| TASK-013 | Untuk PNG export: capture langsung sebagai raw PNG bytes. Transparansi otomatis terjaga karena canvas background transparan pada mode PNG.                                                                                                                                       | ✅         | 2026-03-31 |
| TASK-014 | Pixel ratio: gunakan `MediaQuery.devicePixelRatioOf(context)` pada workspace untuk mendapatkan pixel ratio aktif perangkat, lalu injeksikan ke `ImageExporterImpl` (GUD-CAN-001).                                                                                                | ✅         | 2026-03-31 |

### Implementation Phase 4 — Save Pipeline Orchestration

- GOAL-004: Menghubungkan form → capture → use case → feedback.

| Task     | Description                                                                                                                                                                                                                                                                    | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-015 | Di `_onSavePressed()`: (a) Validate form — jika gagal, return. (b) Panggil `cubit.startSaving()`. (c) Set `_isSaving = true`, rebuild sheet.                                                                                                                                   | ✅         | 2026-03-31 |
| TASK-016 | Canvas capture tidak dilakukan langsung di sheet. `SaveSignatureUseCase` memanggil gateway `ImageExporter`, lalu `ImageExporterImpl` meneruskan ke `captureCanvas()` menggunakan `RepaintBoundary` workspace.                                                                  | ✅         | 2026-03-31 |
| TASK-017 | Buat `SaveSignatureRequest` DTO dari input sheet: `rawFileName` dan `exportFormat`. Panggil `SaveSignatureUseCase.execute(request)` untuk mengorkestrasi validasi, permission, capture, collision resolution, dan save ke storage.                                             | ✅         | 2026-03-31 |
| TASK-018 | Handle `Result<SaveSignatureResponse>`: (a) Success → `cubit.saveCompleted('Tersimpan sebagai <finalFileName>')`, close sheet. (b) Failure → `cubit.saveFailed('Gagal menyimpan: <reason>')`, reset `_isSaving`, lalu close sheet agar inline status region menampilkan error. | ✅         | 2026-03-31 |

### Implementation Phase 5 — Integrasi dengan Workspace

- GOAL-005: Menghubungkan sheet ke workspace action row.

| Task     | Description                                                                                                                                                                                      | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-019 | Di `_ActionRow` (Plan 9, TASK-029), update onPressed "Simpan": `cubit.openSaveDialog()`, lalu `showModalBottomSheet` → `SaveSignatureSheet(cubit: cubit, saveUseCase: saveUseCase)`.             | ✅         | 2026-03-31 |
| TASK-020 | Handle sheet dismiss (user tap Batal atau sheet closed): pastikan `cubit.closeSaveDialog()` dipanggil jika status masih `saveDialogOpen`. Gunakan `.whenComplete()` pada `showModalBottomSheet`. | ✅         | 2026-03-31 |

### Implementation Phase 6 — Testing & Verifikasi

- GOAL-006: Memastikan save flow berfungsi sesuai spec.

| Task     | Description                                                                                                                                                                                                                          | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-021 | Buat widget test `test/features/signature_workspace/presentation/widgets/save_signature_sheet_test.dart`: verify (a) title ada, (b) TextFormField ada, (c) RadioListTile dua opsi, (d) default JPG, (e) button Simpan dan Batal ada. | ✅         | 2026-03-31 |
| TASK-022 | Widget test: nama file kosong → tap Simpan → validation error muncul.                                                                                                                                                                | ✅         | 2026-03-31 |
| TASK-023 | Widget test: nama file terisi → tap Simpan → status cubit berpindah ke `saving`/`saveSuccess` melalui pipeline use case yang di-stub.                                                                                                | ✅         | 2026-03-31 |
| TASK-024 | Widget test: saat `_isSaving == true`, button Batal disabled.                                                                                                                                                                        | ✅         | 2026-03-31 |
| TASK-025 | Unit test `captureCanvas`: sulit di-test tanpa RenderTree. Buat integration test atau skip ke smoke test manual.                                                                                                                     | ⏭️ Skipped | 2026-03-31 |
| TASK-026 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                                               | ✅         | 2026-03-31 |
| TASK-027 | Smoke test manual: jalankan di emulator, gambar → tap Simpan → isi nama → pilih format → tap Simpan → verify file tersimpan di gallery/Pictures.                                                                                     | ⬜ Manual  | —          |

## 3. Alternatives

- **ALT-001**: Menggunakan `Dialog` biasa alih-alih `ModalBottomSheet`.
  Tidak dipilih karena spec mengarahkan ke sheet dan lebih natural di mobile.
- **ALT-002**: Canvas capture menggunakan `dart:ui` `Picture` recording.
  Tidak dipilih karena `RepaintBoundary.toImage()` lebih straightforward dan
  sudah didukung resmi.
- **ALT-003**: Menggunakan `image` package untuk JPG encoding. Bisa
  dipertimbangkan jika Flutter native encode tidak menghasilkan kualitas baik.

## 4. Dependencies

- **DEP-001**: Plan 9 (Workspace Canvas) — `WorkspaceCubit`,
  `RepaintBoundary` key yang dimiliki workspace.
- **DEP-002**: Plan 5 (Application Use Cases) — `SaveSignatureUseCase`,
  `SaveSignatureRequest`, `SaveSignatureResponse`.
- **DEP-003**: Plan 4 (Domain Core Layer) — `ExportFormat` enum, `FileName`
  value object.
- **DEP-004**: Plan 6 (Infrastructure Storage) — `PermissionGatewayImpl`,
  `MediaStorageGatewayImpl`, `TimeProviderImpl`, `ImageExporterImpl`
  (diinjeksi ke use case).
- **DEP-005**: Plan 2 (Theme & Design System) — design tokens untuk styling.

## 5. Files

- **FILE-001**: `lib/src/features/signature_workspace/presentation/widgets/save_signature_sheet.dart` — Sheet widget.
- **FILE-002**: `lib/src/features/signature_workspace/presentation/utils/canvas_capture.dart` — Capture utility.
- **FILE-003**: `lib/src/features/signature_workspace/infrastructure/image_exporter_impl.dart` — Adapter `ImageExporter` ke `captureCanvas()`.
- **FILE-004**: `lib/src/features/signature_workspace/presentation/widgets/action_row.dart` — Update integrasi.
- **FILE-005**: `lib/src/features/signature_workspace/presentation/signature_workspace_page.dart` — DI wiring `SaveSignatureUseCase` + `ImageExporterImpl`.
- **FILE-006**: `test/features/signature_workspace/presentation/widgets/save_signature_sheet_test.dart` — Widget tests.

## 6. Testing

- **TEST-001**: Widget test — form elements ada (title, input, radio, buttons).
- **TEST-002**: Widget test — validation error pada nama kosong.
- **TEST-003**: Widget test — save pipeline mengubah state cubit saat form valid.
- **TEST-004**: Widget test — dismiss disabled saat saving.
- **TEST-005**: `flutter analyze` — 0 issues.
- **TEST-006**: Smoke test manual — full save flow end-to-end.

## 7. Risks & Assumptions

- **RISK-001**: `RepaintBoundary.toImage()` bisa gagal jika canvas belum
  rendered. Mitigasi: guard null check dan feedback error.
- **RISK-002**: JPG encoding dengan white background memerlukan compositing
  manual atau package tambahan. Mitigasi: evaluasi `image` package jika native
  approach tidak cukup.
- **RISK-003**: Dismiss rules kompleks — `isDismissible` dan `enableDrag`
  tidak bisa diubah setelah sheet dibuka. Mitigasi: gunakan `PopScope` atau
  `WillPopScope` internal untuk intercept.
- **ASSUMPTION-001**: `SaveSignatureUseCase` sudah tersedia dari Plan 5 dan
  infrastructure adapters dari Plan 6 sudah diinjeksi.
- **ASSUMPTION-002**: `RepaintBoundary` key tetap dimiliki oleh workspace dan
  diteruskan ke `ImageExporterImpl`, bukan langsung ke `SaveSignatureSheet`.

## 8. Related Specifications / Further Reading

- [Spec Design Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md) — §4.3 Save Form Contract, §4.4 File Name Contract, §4.5 Export Contract, AC-CAN-005 s.d. AC-CAN-010
- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 SaveSignatureSheet wireframe, dismiss rules catatan
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — REQ-FLW-004, AC-FLW-005, AC-FLW-006
- [Spec Infrastructure Android Storage](../spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md) — Permission flow, MediaStore API
- [Plan Application Use Cases](feature-application-usecases-1.md) — SaveSignatureUseCase
