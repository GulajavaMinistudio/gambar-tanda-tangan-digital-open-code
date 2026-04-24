# Specification Package: Migrasi Tanda Tangan Digital ke Flutter Android

## Status Paket

- Status paket: `Normalized for Planning Final`
- Fase SDLC: `Specification`
- Sumber utama: `docs/prd-draft-migrasi-kotlin-ke-flutter.md`
- Tanggal normalisasi: `2026-03-27`

## Tujuan Paket

Paket ini menerjemahkan PRD migrasi aplikasi tanda tangan digital dari Android
native Kotlin ke Flutter Android menjadi spesifikasi teknis yang cukup rinci
untuk masuk ke fase `Plan` tanpa menambah ambiguitas bisnis.

Paket ini dinormalisasi agar konsisten pada empat area:

- status keputusan teknis
- baseline SDK Android
- scope telemetry
- implikasi `edge-to-edge` untuk UI dan QA

## Aturan Status Yang Berlaku

Gunakan istilah berikut secara konsisten saat membaca paket ini:

- `Final`: keputusan sudah dianggap tetap untuk current planning cycle
- `Conditional`: keputusan hanya berlaku bila scope opsional diaktifkan
- `Deferred`: keputusan atau dokumen sengaja ditunda dan tidak masuk current
  planning cycle

## Katalog Dokumen

| Status scope | Dokumen                                                                   | Fokus                                                                                                        |
| ------------ | ------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Mandatory    | `architecture/spec-architecture-flutter-android-target.md`                | arsitektur target Flutter Android, keputusan `BLoC Cubit`, responsive strategy, dan `edge-to-edge` readiness |
| Mandatory    | `design/spec-design-feature-parity-and-user-flows.md`                     | flow pengguna, parity behavior, state utama, dan aturan smartphone atau tablet                               |
| Mandatory    | `design/spec-design-signature-canvas-and-export.md`                       | kontrak canvas, filename, export                                                                             |
| Supporting   | `design/spec-design-visual-direction-and-wireframes.md`                   | arah visual modernisasi v1 dan wireframe Markdown smartphone atau tablet                                     |
| Mandatory    | `infrastructure/spec-infrastructure-android-storage-media-permissions.md` | storage, MediaStore, permission, dan rentang API target                                                      |
| Mandatory    | `process/spec-process-parity-validation-matrix.md`                        | traceability, gate validasi, dan kesiapan QA                                                                 |
| Deferred     | `schema/spec-schema-telemetry-events.md`                                  | referensi future-phase untuk telemetry yang tidak masuk planning saat ini                                    |
| Conditional  | `process/spec-process-release-cutover-kotlin-to-flutter.md`               | cutover dan rollback release bila tim memerlukannya                                                          |

## Keputusan Inti Paket

Keputusan berikut sudah `Final` untuk current planning cycle:

- Platform target v1 adalah `Flutter Android` saja.
- State management resmi untuk aplikasi Flutter v1 adalah `BLoC Cubit`.
- Responsive layout utama untuk smartphone dan tablet memakai pendekatan bawaan
  Flutter berbasis constraint dan ukuran layar.
- `flutter_screenutil` boleh dipakai sebagai helper terbatas untuk skala font,
  spacing, radius, dan token UI sejenis.
- `flutter_screenutil` tidak menjadi fondasi utama untuk breakpoint,
  komposisi layout, atau struktur adaptive smartphone versus tablet.
- `minSdk` mengikuti default Flutter, yaitu `flutter.minSdkVersion`.
- `targetSdk` mengikuti default Flutter, yaitu `flutter.targetSdkVersion`.
- Permission diminta hanya saat aksi simpan benar-benar dijalankan dan Android
  memang memerlukannya.
- Hasil simpan per aksi adalah satu file logis, bukan beberapa versi duplikat.
- Setelah simpan sukses, isi canvas tetap dipertahankan sampai pengguna memilih
  clear atau keluar sendiri.
- Workspace dan surface utama tetap `portrait-only` pada v1, baik di
  smartphone maupun tablet Android.
- Exact visual parity tidak diwajibkan, tetapi parity perilaku flow inti wajib.
- Implikasi target SDK default Flutter, termasuk perilaku `edge-to-edge`, wajib
  diperlakukan sebagai input planning UI, testing, dan QA.

Keputusan berikut berstatus `Conditional`:

- Dokumen cutover release hanya dipakai jika tim ingin memformalkan transisi
  rilis dan rollback.

Keputusan berikut berstatus `Deferred`:

- Telemetry tidak masuk current planning cycle.
- `TTD-014` ditunda ke fase setelah flow inti v1 stabil.
- Dokumen telemetry dipertahankan sebagai referensi future-phase, bukan input
  planning saat ini.

## Artefak Desain UI/UX

Mockup UI/UX telah melalui **3 ronde review** dan disetujui pada **28 Maret
2026**. Artefak ini merupakan referensi visual resmi untuk fase Planning.

### Dokumen Review

| Dokumen                                                                   | Versi | Status     |
| ------------------------------------------------------------------------- | ----- | ---------- |
| [`docs/review-mockup-vs-spec-v1.md`](../docs/review-mockup-vs-spec-v1.md) | 3.0   | ✅ Approved |

Dokumen review berisi hasil cross-check antara setiap mockup dengan spec ini,
termasuk matriks status per item dan per-screen spec mapping untuk referensi
planning.

### Mockup Final (Input Planning)

| Screen             | File Mockup                                                                                                     | Wireframe Spec                    |
| ------------------ | --------------------------------------------------------------------------------------------------------------- | --------------------------------- |
| Splash             | [`docs/mockups/splash_screen_revised/code.html`](../docs/mockups/splash_screen_revised/code.html)               | §4.6 SplashPage                   |
| Main Menu          | [`docs/mockups/main_menu_final_v1.0/code.html`](../docs/mockups/main_menu_final_v1.0/code.html)                 | §4.6 MainMenuPage                 |
| Workspace — Empty  | [`docs/mockups/workspace_empty_final_v1.0/code.html`](../docs/mockups/workspace_empty_final_v1.0/code.html)     | §4.3, §4.6 SignatureWorkspacePage |
| Workspace — Active | [`docs/mockups/workspace_active_final_v1.0/code.html`](../docs/mockups/workspace_active_final_v1.0/code.html)   | §4.3, §4.6, §4.7                  |
| Color Picker       | [`docs/mockups/color_picker_baseline_parity/code.html`](../docs/mockups/color_picker_baseline_parity/code.html) | §4.6 ColorPickerSheet             |
| Save Dialog        | [`docs/mockups/save_dialog_final_v1.0/code.html`](../docs/mockups/save_dialog_final_v1.0/code.html)             | §4.6 SaveSignatureSheet           |
| Help Sheet         | [`docs/mockups/help_sheet_final_v1.0/code.html`](../docs/mockups/help_sheet_final_v1.0/code.html)               | §4.6 HelpSheet                    |
| About Sheet        | [`docs/mockups/about_app_final_v1.0/code.html`](../docs/mockups/about_app_final_v1.0/code.html)                 | §4.6 AboutSheet                   |

Kolom "Wireframe Spec" merujuk ke section dalam
[`design/spec-design-visual-direction-and-wireframes.md`](design/spec-design-visual-direction-and-wireframes.md).

### Design System

Design system "Digital Atelier" didokumentasikan di
[`docs/mockups/verity_flow/DESIGN.md`](../docs/mockups/verity_flow/DESIGN.md).
Design tokens (warna, typography, spacing) yang digunakan di mockup sudah
diselaraskan dengan Material 3 dan spec `§4.2 Design Token Contract`.

## Dokumen Yang Tidak Dibuat Pada Fase Ini

Dokumen berikut tidak dibuat karena berada di luar scope PRD:

- spec backend atau API server
- spec database atau sinkronisasi cloud
- spec iOS
- spec multi-user atau role-based access

## Aturan Pemakaian Paket

- Paket ini adalah input untuk fase `Plan`, bukan pengganti plan.
- Setiap task pada fase `Plan` wajib menaut ke dokumen spec yang relevan.
- Task yang menyentuh layout visual atau responsive UI sebaiknya juga merujuk
  ke dokumen wireframe Markdown.
- Jika PRD berubah, spec harus diperbarui lebih dulu sebelum planning atau
  coding dilanjutkan.
- Requirement `TTD-014` tidak menjadi blocker karena telemetry memang ditunda
  dari planning saat ini.
- Planning final wajib memasukkan task validasi `safe area`, `system insets`,
  dan perilaku `edge-to-edge` pada surface utama.
