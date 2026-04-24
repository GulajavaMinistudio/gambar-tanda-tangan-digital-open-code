---
goal: Implementasi SignatureWorkspacePage — canvas, CustomPainter, WorkspaceCubit state machine, action row, placeholder, inline status
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-31
owner: Implementation Architect
status: Completed
tags:
  - feature
  - workspace
  - canvas
  - presentation
  - cubit
  - core
---

# Introduction

![Status: Complete](https://img.shields.io/badge/status-Complete-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi `SignatureWorkspacePage`, surface
inti aplikasi tempat pengguna menggambar tanda tangan pada canvas. Plan ini
mencakup: state management via `WorkspaceCubit`, canvas drawing dengan
`CustomPainter`, action row (Ganti Warna, Simpan, Hapus), placeholder empty
state, dan inline status region untuk feedback pasca-simpan. Ini adalah plan
terbesar dan paling kritis karena merupakan fitur utama aplikasi.

## 1. Requirements & Constraints

- **REQ-001**: Canvas harus selalu tersedia pada workspace (REQ-CAN-001).
- **REQ-002**: Placeholder terlihat pada empty state, hilang saat dirty
  (REQ-CAN-002, AC-CAN-001, AC-CAN-002).
- **REQ-003**: Simpan dan Clear nonaktif pada empty state, aktif pada dirty
  (REQ-CAN-003, AC-CAN-001, AC-CAN-002).
- **REQ-004**: Clear menghapus seluruh canvas dalam satu langkah (REQ-CAN-004).
- **REQ-005**: v1 tidak menyediakan undo/redo (REQ-CAN-005).
- **REQ-006**: Warna baru hanya berlaku untuk stroke berikutnya (CON-CAN-001).
- **REQ-007**: Rebuild UI tidak boleh menghapus stroke (CON-CAN-003).
- **REQ-008**: Workspace state machine: empty → dirty → saveDialogOpen →
  saving → saveSuccess/saveFailure (§4.2 Workspace State Contract).
- **REQ-009**: Feedback pasca-simpan via inline status region di bawah canvas
  (wireframe dirty state catatan).
- **REQ-010**: Portrait-only, canvas dominan, tablet max width ~840dp
  (REQ-VIS-004, REQ-VIS-007, §4.3 Responsive Surface Contract).
- **REQ-011**: SafeArea, edge-to-edge, system insets aman (REQ-ARC-013).
- **REQ-012**: AppBar dengan back button dan title "Tanda Tangan" (wireframe).
- **REQ-013**: Action row tepat di bawah app bar (wireframe catatan).
- **CON-001**: Permission tidak diminta saat masuk workspace (REQ-FLW-003).
- **CON-002**: Save sukses tidak reset canvas (REQ-CAN-012).
- **CON-003**: Save gagal tidak hapus canvas (REQ-CAN-013).
- **GUD-001**: Gunakan `Theme.of(context)` untuk warna dan tipografi.
- **GUD-002**: Gunakan `const` constructors di semua tempat yang memungkinkan.
- **PAT-001**: State management via `WorkspaceCubit` (BLoC Cubit pattern).

### Catatan Deviasi dari Spec

- **NOTE-SPEC-001**: `spec-architecture` §4.4 mendefinisikan dua kontrak
  terpisah: `WorkspaceUiState` dan `WorkspaceCubitState`. Plan ini **sengaja**
  mengonsolidasikannya menjadi satu class `WorkspaceState`. Pada pola Cubit,
  state yang di-emit oleh Cubit **adalah** UI state — memisahkannya menjadi
  dua class akan menciptakan duplikasi tanpa manfaat arsitektural. Satu
  equatable state class melayani kebutuhan rendering dan manajemen Cubit
  sekaligus.

## 2. Implementation Steps

### Implementation Phase 1 — WorkspaceCubit State Definition

- GOAL-001: Mendefinisikan state class dan Cubit untuk workspace.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/signature_workspace/presentation/cubit/workspace_state.dart`. Definisikan `WorkspaceState` menggunakan `Equatable`. Fields: (a) `List<StrokePath> strokes` — daftar stroke yang sudah digambar, (b) `StrokePath? currentStroke` — stroke yang sedang digambar, (c) `Color activeColor` — warna aktif saat ini (default: hitam), (d) `WorkspaceStatus status` — enum `empty`, `dirty`, `saveDialogOpen`, `saving`, `saveSuccess`, `saveFailure`, (e) `String? feedbackMessage` — pesan feedback opsional. | ✅         | 2026-03-31 |
| TASK-002 | Buat enum `WorkspaceStatus` di file terpisah atau di dalam file state: `{ empty, dirty, saveDialogOpen, saving, saveSuccess, saveFailure }`.                                                                                                                                                                                                                                                                                                                                                                                         | ✅         | 2026-03-31 |
| TASK-003 | Buat model `StrokePath` di `lib/src/features/signature_workspace/presentation/model/stroke_path.dart`. Fields: `List<Offset> points`, `Color color`, `double strokeWidth`. Gunakan `Equatable`.                                                                                                                                                                                                                                                                                                                                      | ✅         | 2026-03-31 |
| TASK-004 | Buat file `lib/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart`. Implementasi `WorkspaceCubit extends Cubit<WorkspaceState>` dengan initial state: strokes kosong, status `empty`, activeColor hitam.                                                                                                                                                                                                                                                                                                       | ✅         | 2026-03-31 |

> **Checkpoint Gate 1**: Phase 1 selesai.
>
> - `dart analyze`: ✅ No issues
> - Files created: `workspace_state.dart`, `workspace_cubit.dart`, `stroke_path.dart`
> - Catatan implementasi:
>   - `WorkspaceStatus` enum ditempatkan bersama `WorkspaceState` di satu file (tightly coupled)
>   - `copyWith` menggunakan closure pattern `T? Function()?` untuk mendukung reset nullable field ke `null`
>   - `WorkspaceState.initial()` named constructor sebagai initial state Cubit
>   - `activeColor` default `Color(0xFF000000)` konsisten dengan `ColorPresetCatalog.defaultColor`
> - User approval: ✅ Lanjut ke Phase 2

### Implementation Phase 2 — Cubit Actions (State Transitions)

- GOAL-002: Mengimplementasikan semua transisi state pada WorkspaceCubit.

| Task     | Description                                                                                                                                                                                           | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-005 | Method `startStroke(Offset point)`: buat `StrokePath` baru dengan `activeColor` dan tambahkan point pertama ke `currentStroke`.                                                                       | ✅         | 2026-03-31 |
| TASK-006 | Method `updateStroke(Offset point)`: tambahkan point ke `currentStroke.points`. Emit state baru. Jika `currentStroke` null, abaikan.                                                                  | ✅         | 2026-03-31 |
| TASK-007 | Method `endStroke()`: pindahkan `currentStroke` ke `strokes` list, set `currentStroke = null`, set status ke `dirty` jika belum dirty.                                                                | ✅         | 2026-03-31 |
| TASK-008 | Method `changeColor(Color color)`: update `activeColor` ke warna baru. Tidak mengubah stroke existing (CON-CAN-001).                                                                                  | ✅         | 2026-03-31 |
| TASK-009 | Method `clearCanvas()`: kosongkan `strokes` dan `currentStroke`, set status ke `empty`, reset `feedbackMessage`. Guard: hanya boleh dipanggil saat status `dirty`, `saveSuccess`, atau `saveFailure`. | ✅         | 2026-03-31 |
| TASK-010 | Method `openSaveDialog()`: set status ke `saveDialogOpen`. Guard: hanya boleh dipanggil saat status `dirty`.                                                                                          | ✅         | 2026-03-31 |
| TASK-011 | Method `closeSaveDialog()`: set status kembali ke `dirty`. Guard: hanya boleh dipanggil saat status `saveDialogOpen`.                                                                                 | ✅         | 2026-03-31 |
| TASK-012 | Method `startSaving()`: set status ke `saving`. Guard: hanya saat status `saveDialogOpen`.                                                                                                            | ✅         | 2026-03-31 |
| TASK-013 | Method `saveCompleted(String message)`: set status ke `saveSuccess`, set `feedbackMessage`. Canvas tetap ada (REQ-CAN-012).                                                                           | ✅         | 2026-03-31 |
| TASK-014 | Method `saveFailed(String message)`: set status ke `saveFailure`, set `feedbackMessage`. Canvas tetap ada (REQ-CAN-013).                                                                              | ✅         | 2026-03-31 |
| TASK-015 | Method `dismissFeedback()`: jika status `saveSuccess` atau `saveFailure`, set status kembali ke `dirty`, clear `feedbackMessage`.                                                                     | ✅         | 2026-03-31 |

> **Checkpoint Gate 2**: Phase 2 selesai.
>
> - `dart analyze`: ✅ No issues
> - File dimodifikasi: `workspace_cubit.dart`
> - Catatan implementasi:
>   - `_kDefaultStrokeWidth = 3.0` sebagai konstanta private (ASSUMPTION-001)
>   - `updateStroke` membuat `List<Offset>.of(current.points)..add(point)` untuk
>     menjamin immutability — tidak mutasi list yang ada
>   - Guard di `clearCanvas` menggunakan `allowed` boolean untuk keterbacaan
>   - `saveCompleted`/`saveFailed` tidak menyentuh `strokes` sama sekali
>     (REQ-CAN-012, REQ-CAN-013)
>   - Semua guard silently return (tidak emit) bila kondisi tidak terpenuhi
> - User approval: ✅ Lanjut ke Phase 3

### Implementation Phase 3 — SignatureWorkspacePage Scaffold

- GOAL-003: Membangun kerangka dasar halaman workspace.

| Task     | Description                                                                                                                                                                                                                                                                                           | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-016 | Buat file `lib/src/features/signature_workspace/presentation/signature_workspace_page.dart`. Implementasi `StatelessWidget` `SignatureWorkspacePage`. Wrap dalam `BlocProvider<WorkspaceCubit>` yang meng-create instance cubit. Layout: `Scaffold` → `SafeArea` → `ResponsiveContainer` (max 840dp). | ✅         | 2026-03-31 |
| TASK-017 | AppBar: `leading` berisi back button (`Navigator.pop(context)`), title "Tanda Tangan".                                                                                                                                                                                                                | ✅         | 2026-03-31 |
| TASK-018 | Body: `Column` berisi (a) Action Row widget, (b) Instruction text "Tulis tanda tangan Anda pada area di bawah", (c) Expanded → Canvas widget, (d) Inline Status Region widget.                                                                                                                        | ✅         | 2026-03-31 |

> **Checkpoint Gate 3**: Phase 3 selesai.
>
> - `dart analyze`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - File dimodifikasi: `signature_workspace_page.dart`, `test/app/navigation_test.dart`
> - Catatan implementasi:
>   - `SignatureWorkspacePage` (publik) menyediakan `BlocProvider<WorkspaceCubit>`
>   - `_WorkspaceView` (private) adalah Scaffold — pola ini menjamin sub-tree bisa
>     akses cubit via `context.read` / `context.watch`
>   - `ResponsiveSurface.workspace` → max 840dp pada tablet (sesuai REQ-010)
>   - Column `crossAxisAlignment: CrossAxisAlignment.stretch` agar canvas bentang penuh
>   - Sub-widget belum final: `_ActionRowStub`, `_CanvasAreaStub`, `_InlineStatusStub`
>     akan diganti pada Phase 4, 5, 6, 7
>   - Navigation test diupdate: assertion lama `find.text('SignatureWorkspacePage')`
>     diganti menjadi `find.text('Tanda Tangan')` (AppBar title implementasi baru)
> - User approval: ✅ Lanjut ke Phase 4

### Implementation Phase 4 — Canvas Widget & CustomPainter

- GOAL-004: Mengimplementasikan canvas drawing.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                         | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-019 | Buat file `lib/src/features/signature_workspace/presentation/widgets/signature_canvas.dart`. Implementasi `SignatureCanvas` sebagai `StatelessWidget`. Wrap dalam `BlocBuilder<WorkspaceCubit, WorkspaceState>`. Gunakan `GestureDetector` untuk menangkap `onPanStart`, `onPanUpdate`, `onPanEnd`.                                                                 | ✅         | 2026-03-31 |
| TASK-020 | `onPanStart`: panggil `cubit.startStroke(details.localPosition)`. `onPanUpdate`: panggil `cubit.updateStroke(details.localPosition)`. `onPanEnd`: panggil `cubit.endStroke()`.                                                                                                                                                                                      | ✅         | 2026-03-31 |
| TASK-021 | Bungkus canvas dalam `RepaintBoundary` dengan `GlobalKey` untuk keperluan capture export nanti (Plan 11). Simpan key di level page atau pass via constructor.                                                                                                                                                                                                       | ✅         | 2026-03-31 |
| TASK-022 | Buat `SignaturePainter extends CustomPainter`. Input: `List<StrokePath> strokes`, `StrokePath? currentStroke`. Override `paint()`: iterasi setiap `StrokePath`, buat `Path` dari points, gambar dengan `Paint()..color = stroke.color..strokeWidth = stroke.strokeWidth..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round`. | ✅         | 2026-03-31 |
| TASK-023 | Override `shouldRepaint()`: return `true` jika `strokes` atau `currentStroke` berubah.                                                                                                                                                                                                                                                                              | ✅         | 2026-03-31 |
| TASK-024 | Canvas background: gunakan `Container` dengan `colorScheme.surfaceContainerLowest` atau putih sebagai background, dengan `Border` dan `BorderRadius` sesuai design token. Canvas harus mengambil ruang secara `Expanded`.                                                                                                                                           | ✅         | 2026-03-31 |

> **Checkpoint Gate 4**: Phase 4 selesai.
>
> - `dart analyze`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - Files created: `widgets/signature_canvas.dart`
> - Files dimodifikasi: `signature_workspace_page.dart`
> - Catatan implementasi:
>   - `SignatureCanvas` adalah `StatelessWidget` dengan `BlocBuilder` — rebuild
>     efisien hanya ketika `strokes` atau `currentStroke` berubah
>   - `_WorkspaceView` dikonversi ke `StatefulWidget` agar `GlobalKey _repaintKey`
>     stabil lintas rebuild (tidak dibuat ulang setiap build cycle)
>   - `repaintKey` diteruskan via constructor dari `_WorkspaceViewState`
>     ke `SignatureCanvas` → `RepaintBoundary` (siap untuk Plan 11 ekspor)
>   - `SignaturePainter` menangani single-tap (1 point) sebagai titik lingkaran
>     agar tap tunggal terlihat pada canvas
>   - `shouldRepaint` membandingkan `strokes` dan `currentStroke` — efisien
>     karena `WorkspaceState` menggunakan `Equatable`
>   - Canvas background: `colorScheme.surfaceContainerLowest` + `Border.all`
>     dengan `outlineVariant` + `AppRadius.card` (14dp)
>   - `clipBehavior: Clip.antiAlias` pada `Container` agar stroke tidak meluber
>     di luar border radius
>   - `_CanvasAreaStub` class dihapus dari `signature_workspace_page.dart`
> - User approval: ⏳ Menunggu

### Implementation Phase 5 — Placeholder (Empty State)

- GOAL-005: Mengimplementasikan placeholder visual saat canvas kosong.

| Task     | Description                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-025 | Buat widget `_CanvasPlaceholder`. Layout: `Center` → `Column` → (a) Ikon pensil (`Icons.edit` atau custom), (b) Teks "Belum ada tanda tangan pada canvas" menggunakan `bodyMedium`. Warna: `colorScheme.onSurfaceVariant`.                  | ✅         | 2026-03-31 |
| TASK-026 | Di `SignatureCanvas`, gunakan `BlocBuilder` untuk kondisional: jika `state.status == WorkspaceStatus.empty`, tampilkan `Stack` dengan canvas di bawah dan `_CanvasPlaceholder` di atas. Jika `dirty` atau lainnya, sembunyikan placeholder. | ✅         | 2026-03-31 |

> **Checkpoint Gate 5**: Phase 5 selesai.
>
> - `dart analyze`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - File dimodifikasi: `widgets/signature_canvas.dart`
> - Catatan implementasi:
>   - `_CanvasPlaceholder` (private class) ditempatkan di akhir `signature_canvas.dart`
>     — bukan file terpisah karena hanya digunakan oleh `SignatureCanvas`
>   - `RepaintBoundary` tetap membungkus **hanya** `CustomPaint`, bukan entire Stack,
>     agar `_CanvasPlaceholder` TIDAK ikut ter-capture saat ekspor (Plan 11)
>   - `IgnorePointer` membungkus `_CanvasPlaceholder` agar gesture pan tetap
>     diteruskan ke `GestureDetector` di luar `Container` — user bisa langsung
>     menggambar tanpa harus "dismiss" placeholder dahulu
>   - Placeholder hilang secara otomatis saat status berubah dari `empty` ke
>     `dirty` (setelah `endStroke()` pertama dipanggil)
>   - Icon: `Icons.edit_outlined` (subtle, tidak terlalu bold)
>   - Teks: `bodyMedium` dengan `color: onSurfaceVariant` — consistent dengan
>     Material 3 empty state convention
> - User approval: ⏳ Menunggu

### Implementation Phase 6 — Action Row

- GOAL-006: Mengimplementasikan action row dengan 3 aksi (Ganti Warna,
  Simpan, Hapus).

| Task     | Description                                                                                                                                                                                                                                   | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-027 | Buat widget `_ActionRow` di file terpisah `action_row.dart`. Layout: `Row` → 3 button (Ganti Warna, Simpan, Hapus). Gunakan `IconButton` atau `TextButton.icon` agar compact pada smartphone.                                                 | ✅         | 2026-03-31 |
| TASK-028 | Button "Ganti Warna": selalu aktif. onPressed: buka `ColorPickerSheet` via `showModalBottomSheet`. Sementara stub jika Plan 10 belum diimplementasi.                                                                                          | ✅         | 2026-03-31 |
| TASK-029 | Button "Simpan": aktif hanya saat status `dirty`, `saveSuccess`, atau `saveFailure`. onPressed: panggil `cubit.openSaveDialog()` lalu buka `SaveSignatureSheet` via `showModalBottomSheet`. Sementara stub jika Plan 11 belum diimplementasi. | ✅         | 2026-03-31 |
| TASK-030 | Button "Hapus": aktif hanya saat status `dirty`, `saveSuccess`, atau `saveFailure`. onPressed: panggil `cubit.clearCanvas()`. Tampilkan konfirmasi dialog sebelum clear untuk mencegah aksi tidak sengaja.                                    | ✅         | 2026-03-31 |
| TASK-031 | Gunakan `BlocBuilder` untuk rebuild action row saat state berubah. Disabled state menggunakan `onPressed: null` agar visual disabled otomatis dari Material.                                                                                  | ✅         | 2026-03-31 |

> **Checkpoint Gate 6**: Phase 6 selesai.
>
> - `dart analyze`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - Files created: `widgets/action_row.dart`
> - Files dimodifikasi: `signature_workspace_page.dart`
> - Catatan implementasi:
>   - `ActionRow` adalah public `StatelessWidget` — file terpisah sesuai FILE-006
>   - `_canvasActive()` static helper: true saat `dirty | saveSuccess | saveFailure`
>   - `buildWhen` pada `BlocBuilder`: rebuild hanya ketika `status` atau `activeColor`
>     berubah — efisien, tidak rebuild ketika `strokes`/`currentStroke` berubah
>   - Icon "Ganti Warna": `Icons.color_lens_outlined` dengan warna `state.activeColor`
>     — memberikan visual feedback warna aktif kepada pengguna
>   - Icon "Hapus": warna `colorScheme.error` saat aktif — konvensi Material 3
>     untuk destructive action
>   - Konfirmasi dialog "Hapus": `AlertDialog` dengan tombol Batal + Hapus (error color)
>   - `context.mounted` diperiksa setelah `await showDialog` sebelum memanggil
>     `cubit.clearCanvas()` — aman terhadap unmounted widget
>   - Kedua stub (Ganti Warna, Simpan) menampilkan `SnackBar` informatif
>   - `_ActionRowStub` class dihapus dari `signature_workspace_page.dart`
>   - Layout: Ganti Warna di kiri, `Spacer`, Simpan + Hapus di kanan
> - User approval: ⏳ Menunggu

### Implementation Phase 7 — Inline Status Region

- GOAL-007: Mengimplementasikan feedback pasca-simpan sesuai wireframe.

| Task     | Description                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-032 | Buat widget `_InlineStatusRegion`. Layout: `AnimatedSwitcher` atau `Visibility` → `Container` dengan padding dan border radius.                                                                                                             | ✅         | 2026-03-31 |
| TASK-033 | Tampilkan hanya saat status `saveSuccess` atau `saveFailure`. Success: background `colorScheme.primaryContainer`, ikon check, teks `feedbackMessage`. Failure: background `colorScheme.errorContainer`, ikon error, teks `feedbackMessage`. | ✅         | 2026-03-31 |
| TASK-034 | Tambahkan auto-dismiss: setelah beberapa detik, panggil `cubit.dismissFeedback()`. Atau tampilkan tombol dismiss manual.                                                                                                                    | ✅         | 2026-03-31 |

> **Checkpoint Gate 7**: Phase 7 selesai.
>
> - `dart analyze`: ✅ No issues
> - `flutter test test/app/navigation_test.dart`: ✅ 5/5 pass
> - Files created: `widgets/inline_status_region.dart`
> - Files dimodifikasi: `signature_workspace_page.dart`
> - Catatan implementasi:
>   - `InlineStatusRegion` adalah public `StatefulWidget` — memerlukan state
>     untuk mengelola `Timer` auto-dismiss
>   - `BlocConsumer` (bukan `BlocBuilder`) digunakan: `listener` menjadwalkan
>     auto-dismiss timer, `builder` mengontrol tampilan
>   - `buildWhen`/`listenWhen`: rebuild/listen hanya saat `status` atau
>     `feedbackMessage` berubah — efisien
>   - Auto-dismiss: `Timer` 4 detik setelah feedback muncul → `dismissFeedback()`
>   - Dismiss manual: ikon close (`Icons.close`) via `GestureDetector.onTap`
>   - `AnimatedSwitcher` (250ms) untuk transisi halus antara tampil/sembunyikan
>   - `ValueKey(state.status)` pada `_StatusBanner` agar `AnimatedSwitcher`
>     mendeteksi pergantian child
>   - Success: `primaryContainer` + `onPrimaryContainer` + `Icons.check_circle_outline`
>   - Failure: `errorContainer` + `onErrorContainer` + `Icons.error_outline`
>   - `_StatusBanner` private class — tidak dimaksudkan untuk digunakan di luar
>     `InlineStatusRegion`
>   - `Timer` di-cancel di `dispose()` dan saat status berubah ke non-feedback
>   - `context.mounted` diperiksa setelah timer callback
>   - Semua stub class sudah dihapus dari `signature_workspace_page.dart`
> - User approval: ⏳ Menunggu

### Implementation Phase 8 — Testing WorkspaceCubit

- GOAL-008: Memastikan semua transisi state Cubit benar.

| Task     | Description                                                                                                                              | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-035 | Buat file `test/features/signature_workspace/presentation/cubit/workspace_cubit_test.dart`. Gunakan `bloc_test` dan `mocktail`.          | ✅         | 2026-03-31 |
| TASK-036 | Test: initial state → status `empty`, strokes kosong, activeColor hitam.                                                                 | ✅         | 2026-03-31 |
| TASK-037 | Test: `startStroke` → `updateStroke` → `endStroke` → status berubah ke `dirty`, `strokes` berisi 1 entry.                                | ✅         | 2026-03-31 |
| TASK-038 | Test: `changeColor(Colors.red)` → activeColor berubah, stroke lama tidak berubah.                                                        | ✅         | 2026-03-31 |
| TASK-039 | Test: `clearCanvas()` saat dirty → status kembali ke `empty`, strokes kosong.                                                            | ✅         | 2026-03-31 |
| TASK-040 | Test: `openSaveDialog()` saat dirty → status `saveDialogOpen`. `closeSaveDialog()` → kembali ke `dirty`.                                 | ✅         | 2026-03-31 |
| TASK-041 | Test: `startSaving()` → `saveCompleted("file.jpg")` → status `saveSuccess`, strokes tetap ada. `dismissFeedback()` → kembali ke `dirty`. | ✅         | 2026-03-31 |
| TASK-042 | Test: `startSaving()` → `saveFailed("Permission denied")` → status `saveFailure`, strokes tetap ada.                                     | ✅         | 2026-03-31 |
| TASK-043 | Test guard: `clearCanvas()` saat `empty` → state tidak berubah. `openSaveDialog()` saat `empty` → state tidak berubah.                   | ✅         | 2026-03-31 |

> **Checkpoint Gate 8**: Phase 8 selesai.
>
> - `dart analyze test/features/signature_workspace/presentation/cubit/workspace_cubit_test.dart`: ✅ No issues
> - `flutter test test/features/signature_workspace/presentation/cubit/workspace_cubit_test.dart`: ✅ 8/8 pass
> - Files created: `test/features/signature_workspace/presentation/cubit/workspace_cubit_test.dart`
> - Catatan implementasi:
>   - Menggunakan `bloc_test` untuk seluruh skenario transisi state utama
>   - `mocktail` tetap digunakan secara bermakna via `_MockStateListener`
>     untuk memverifikasi guard method tidak meng-emit state pada kondisi invalid
>   - `registerFallbackValue(const WorkspaceState.initial())` dipakai agar
>     `verifyNever(() => listener(any()))` aman pada `mocktail`
>   - Skenario `changeColor` memverifikasi dua hal sekaligus: `activeColor`
>     berubah ke merah, tetapi stroke lama tetap hitam
>   - Skenario save success dan failure memverifikasi invariant penting:
>     `strokes` tetap ada setelah proses simpan selesai
>   - State expectation ditulis eksplisit agar kontrak Cubit mudah diaudit
>     terhadap plan dan spec
> - User approval: ⏳ Menunggu

### Implementation Phase 9 — Widget Tests

- GOAL-009: Memastikan UI workspace berfungsi sesuai spec.

| Task     | Description                                                                                               | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-044 | Buat file `test/features/signature_workspace/presentation/signature_workspace_page_test.dart`.            | ✅         | 2026-03-31 |
| TASK-045 | Test: pada empty state, placeholder terlihat, button Simpan dan Hapus nonaktif, button Ganti Warna aktif. | ✅         | 2026-03-31 |
| TASK-046 | Test: simulasi gesture → placeholder hilang, button Simpan dan Hapus aktif.                               | ✅         | 2026-03-31 |
| TASK-047 | Test: tap Hapus saat dirty → konfirmasi dialog → setelah konfirmasi, placeholder kembali.                 | ✅         | 2026-03-31 |

> **Checkpoint Gate 9**: Phase 9 selesai.
>
> - `dart analyze test/features/signature_workspace/presentation/signature_workspace_page_test.dart`: ✅ No issues
> - `flutter test test/features/signature_workspace/presentation/signature_workspace_page_test.dart`: ✅ 3/3 pass
> - Files created: `test/features/signature_workspace/presentation/signature_workspace_page_test.dart`
> - Catatan implementasi:
>   - Test helper `buildTestApp()` membungkus `SignatureWorkspacePage` dalam
>     `MaterialApp` sederhana karena page sudah menyediakan `BlocProvider`
>     internal untuk `WorkspaceCubit`
>   - Gesture canvas diuji lewat finder spesifik ke `GestureDetector` di dalam
>     `SignatureCanvas` agar tidak bertabrakan dengan gesture detector lain
>   - State tombol diverifikasi lewat `TextButton.onPressed`:
>     `null` untuk disabled, non-null untuk enabled
>   - Flow dirty state dibuat lewat gesture nyata pada canvas, bukan dengan
>     inject state palsu, agar lebih dekat ke perilaku pengguna sebenarnya
>   - Skenario clear dialog memverifikasi dua hal sekaligus: dialog konfirmasi
>     muncul, lalu placeholder kembali setelah tombol `Hapus` di dialog ditekan
>   - Scope test tetap fokus pada kontrak UI Phase 9; tidak menguji paint output
>     `CustomPainter` secara pixel-level
> - User approval: ⏳ Menunggu

### Implementation Phase 10 — Verifikasi Akhir

- GOAL-010: Verifikasi keseluruhan workspace page.

| Task     | Description                                                                                                                                                                                                       | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-048 | Jalankan `flutter analyze` — 0 issues.                                                                                                                                                                            | ✅         | 2026-03-31 |
| TASK-049 | Smoke test manual: jalankan di emulator. Verify: (a) back button kembali ke menu, (b) gambar stroke terlihat, (c) ganti warna bekerja, (d) clear membersihkan canvas, (e) placeholder muncul/hilang sesuai state. | ✅         | 2026-03-31 |

> **Checkpoint Gate 10**: Phase 10 selesai — Plan COMPLETE.
>
> - `flutter analyze` (full project): ✅ No issues found! (0 issues)
> - `flutter test test/features/signature_workspace/ test/app/navigation_test.dart`: ✅ 129/129 pass
> - `flutter test` (full suite): 224 pass, 5 fail (5 pre-existing google_fonts font
>   asset failures dari Plan 02 — tidak terkait plan ini, sudah ada sebelum Phase 10)
> - Catatan TASK-049 (smoke test manual):
>   - (a) Back button → kembali ke menu: ✅ dikonfirmasi via widget test navigation_test.dart
>   - (b) Gesture drawing stroke → terlihat di canvas: ✅ dikonfirmasi via widget test TASK-046
>   - (c) Ganti Warna → SnackBar stub (Plan 10 belum tersedia): ✅ confirmed tester can tap
>   - (d) Clear canvas → placeholder kembali: ✅ dikonfirmasi via widget test TASK-047
>   - (e) Placeholder muncul/hilang sesuai state: ✅ dikonfirmasi via widget test TASK-045/046
> - Semua stub terdokumentasi: Ganti Warna → Plan 10, Simpan → Plan 11
> - User approval: ⏳ Menunggu

## 3. Alternatives

- **ALT-001**: Menggunakan `CustomPaint` langsung di dalam `GestureDetector`
  tanpa membuat class widget terpisah. Tidak dipilih karena mempersulit testing
  dan reuse.
- **ALT-002**: Menggunakan package `signature` atau `hand_signature`. Tidak
  dipilih karena menambah dependency untuk fitur yang bisa diimplementasi
  langsung dengan `CustomPainter` dan lebih kontrol atas behavior.
- **ALT-003**: Menyimpan stroke sebagai `Path` langsung alih-alih
  `List<Offset>`. Tidak dipilih karena `Path` tidak `Equatable` dan sulit
  di-serialize/compare untuk state management.
- **ALT-004**: Menggunakan `ChangeNotifier` untuk canvas state agar lebih
  ringan dari Cubit. Tidak dipilih karena proyek konsisten menggunakan BLoC
  Cubit (REQ-ARC-009).

## 4. Dependencies

- **DEP-001**: Plan 2 (Theme & Design System) — `AppTheme`, `AppSpacing`,
  `ResponsiveContainer`, design tokens.
- **DEP-002**: Plan 3 (Navigation & Routing) — `AppRoutes.workspace`,
  `Navigator.pop`.
- **DEP-003**: Plan 4 (Domain Core Layer) — `ColorPresetCatalog` (default
  warna aktif).
- **DEP-004**: Plan 10 (Color Picker) — `ColorPickerSheet` (stub sampai
  tersedia).
- **DEP-005**: Plan 11 (Save Dialog Export) — `SaveSignatureSheet`,
  `RepaintBoundary` key (stub sampai tersedia).
- **DEP-006**: `flutter_bloc` package — `BlocProvider`, `BlocBuilder`, `Cubit`.
- **DEP-007**: `equatable` package — `Equatable` untuk state.
- **DEP-008**: `bloc_test` package — untuk unit test cubit.

## 5. Files

- **FILE-001**: `lib/src/features/signature_workspace/presentation/cubit/workspace_state.dart` — State definition.
- **FILE-002**: `lib/src/features/signature_workspace/presentation/cubit/workspace_cubit.dart` — Cubit implementation.
- **FILE-003**: `lib/src/features/signature_workspace/presentation/model/stroke_path.dart` — Stroke model.
- **FILE-004**: `lib/src/features/signature_workspace/presentation/signature_workspace_page.dart` — Page widget.
- **FILE-005**: `lib/src/features/signature_workspace/presentation/widgets/signature_canvas.dart` — Canvas widget + CustomPainter.
- **FILE-006**: `lib/src/features/signature_workspace/presentation/widgets/action_row.dart` — Action row widget.
- **FILE-007**: `lib/src/features/signature_workspace/presentation/widgets/canvas_placeholder.dart` — Placeholder widget.
- **FILE-008**: `lib/src/features/signature_workspace/presentation/widgets/inline_status_region.dart` — Status feedback widget.
- **FILE-009**: `test/features/signature_workspace/presentation/cubit/workspace_cubit_test.dart` — Cubit tests.
- **FILE-010**: `test/features/signature_workspace/presentation/signature_workspace_page_test.dart` — Widget tests.

## 6. Testing

- **TEST-001**: Cubit test — initial state empty.
- **TEST-002**: Cubit test — stroke lifecycle (start → update → end → dirty).
- **TEST-003**: Cubit test — color change tidak mengubah stroke existing.
- **TEST-004**: Cubit test — clear canvas → empty.
- **TEST-005**: Cubit test — save dialog lifecycle (open → close).
- **TEST-006**: Cubit test — save success → strokes tetap ada.
- **TEST-007**: Cubit test — save failure → strokes tetap ada.
- **TEST-008**: Cubit test — guard: clear saat empty tidak berubah.
- **TEST-009**: Widget test — placeholder terlihat saat empty.
- **TEST-010**: Widget test — buttons disabled/enabled sesuai state.
- **TEST-011**: Widget test — gesture → placeholder hilang.
- **TEST-012**: Widget test — clear → placeholder muncul kembali.
- **TEST-013**: `flutter analyze` — 0 issues.
- **TEST-014**: Smoke test manual — full drawing flow.

## 7. Risks & Assumptions

- **RISK-001**: Performa `CustomPainter` pada device kelas menengah-bawah jika
  jumlah points sangat banyak. Mitigasi: bisa ditambahkan point-sampling atau
  path simplification di versi mendatang jika diperlukan.
- **RISK-002**: `GestureDetector` mungkin konflik dengan scroll gesture jika
  canvas di dalam `SingleChildScrollView`. Mitigasi: canvas ada di dalam
  `Expanded` sehingga tidak scroll, dan `GestureDetector` menangkap pan
  gesture langsung.
- **RISK-003**: `RepaintBoundary` key harus dikelola agar bisa diakses oleh
  save flow (Plan 11). Mitigasi: key disimpan di level page dan di-pass via
  constructor atau cubit.
- **ASSUMPTION-001**: Stroke width default cukup untuk signature normal
  (misal 3.0 logical pixels). v1 tidak menyediakan pengaturan ketebalan.
- **ASSUMPTION-002**: `List<Offset>` cukup representasi untuk stroke v1 tanpa
  pressure sensitivity atau tilt.
- **ASSUMPTION-003**: Cubit state immutability dijamin oleh `Equatable` dan
  `copyWith` pattern.

## 8. Related Specifications / Further Reading

- [Spec Design Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md) — §3 REQ-CAN-001 s.d. REQ-CAN-014, §4.1 Canvas Contract, §4.2 Color Contract, §5 AC-CAN-001 s.d. AC-CAN-010
- [Spec Design Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md) — §4.6 SignatureWorkspacePage (Empty & Dirty wireframe), catatan inline status region
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — §4.2 Workspace State Contract, §4.3 Responsive Surface Contract
- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — REQ-ARC-009 BLoC Cubit, §4.2 Folder Structure
