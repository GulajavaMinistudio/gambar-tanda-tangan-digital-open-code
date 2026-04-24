---
title: "Review Mockup UI/UX vs Dokumen Spec — Flutter Migration v1"
version: "3.0"
date_created: "2026-03-28"
last_updated: "2026-03-28"
owner: "Specification Architect"
status: "Approved"
review_round: 3
tags:
  - review
  - mockup
  - design
  - spec
  - flutter
  - android
---

# Review Mockup UI/UX vs Dokumen Spec — Flutter Migration v1

![Status: Approved](https://img.shields.io/badge/status-Approved-brightgreen)

Dokumen ini adalah laporan cross-check resmi antara desain mockup dari tim
UI/UX Designer terhadap dokumen spesifikasi teknis v1.

> **Review Round 1** (v1.0): 6 kritikal, 6 medium, 4 low ditemukan.
> **Review Round 2** (v2.0): 12/16 resolved, 4 parsial.
> **Review Round 3** (v3.0 — FINAL): **Seluruh 16 item + 4 temuan baru
> telah RESOLVED.** Mockup **APPROVED** untuk fase Planning.

---

## 1. Ringkasan Eksekutif — Review Round 3 (FINAL)

### Skor Penyelesaian

| Kategori               | Total Item | ✅ Resolved    | ⚠️ Parsial | ❌ Belum |
| ---------------------- | ---------- | ------------- | --------- | ------- |
| **Deviasi Kritikal** 🔴 | 6          | **6**         | 0         | 0       |
| **Deviasi Medium** 🟡   | 6          | **6**         | 0         | 0       |
| **Deviasi Low** 🟢      | 4          | **4**         | 0         | 0       |
| **Temuan Baru R2**     | 4          | **4**         | 0         | 0       |
| **Total**              | **20**     | **20 (100%)** | **0**     | **0**   |

**Kesimpulan Round 3:** Tim UI/UX telah menyelesaikan **seluruh item** yang
dilaporkan pada Round 1 dan Round 2. File mockup final ditandai dengan
sufiks `_final_v1.0`. Dua area utama yang diminta untuk diperbaiki
pada Round 2 sudah **sepenuhnya terselesaikan:**

1. ✅ **`save_dialog_final_v1.0`** — Hamburger menu, user avatar, dan
   navigation links "Riwayat"/"Pengaturan" telah **dihapus**. Top app bar
   sekarang konsisten: **[Back] + "Tanda Tangan"**.
2. ✅ **User Avatar pada workspace screens** — Avatar telah **dihapus** dari
   `workspace_empty_final_v1.0` dan `workspace_active_final_v1.0`.

**Status: MOCKUP APPROVED — Siap untuk fase Planning.**

---

## 2. Referensi Dokumen

Mockup final yang di-review (Round 3):

| File Final                                            | Deskripsi                  | Status |
| ----------------------------------------------------- | -------------------------- | ------ |
| `docs/mockups/verity_flow/DESIGN.md`                  | Design system              | ✅      |
| `docs/mockups/splash_screen_revised/code.html`        | Splash screen              | ✅      |
| `docs/mockups/main_menu_final_v1.0/code.html`         | Main menu                  | ✅      |
| `docs/mockups/workspace_empty_final_v1.0/code.html`   | Workspace — empty state    | ✅      |
| `docs/mockups/workspace_active_final_v1.0/code.html`  | Workspace — dirty/active   | ✅      |
| `docs/mockups/save_dialog_final_v1.0/code.html`       | Save dialog (bottom sheet) | ✅      |
| `docs/mockups/help_sheet_final_v1.0/code.html`        | Help sheet                 | ✅      |
| `docs/mockups/color_picker_baseline_parity/code.html` | Color picker               | ✅      |
| `docs/mockups/about_app_final_v1.0/code.html`         | About app sheet            | ✅      |

Spec yang menjadi acuan (sama dengan Round 1):

| Dokumen                                                         | Versi            |
| --------------------------------------------------------------- | ---------------- |
| `docs/prd-draft-migrasi-kotlin-ke-flutter.md`                   | 0.3-draft-review |
| `spec/design/spec-design-visual-direction-and-wireframes.md`    | 1.1-draft        |
| `spec/design/spec-design-feature-parity-and-user-flows.md`      | 1.2-draft        |
| `spec/design/spec-design-signature-canvas-and-export.md`        | 1.0-draft        |
| `spec/architecture/spec-architecture-flutter-android-target.md` | 1.3-draft        |

---

## 3. Status Deviasi Kritikal 🔴 — Review Round 2

### DEV-CRIT-01 — Bottom Navigation Bar — ✅ RESOLVED

**Status:** Bottom navigation bar telah **dihapus** dari seluruh screen revisi.
`workspace_active_revised` bahkan memiliki komentar HTML eksplisit:
`<!-- Bottom Navigation removed as per DEV-CRIT-01 -->`. Tidak ada bottom
navigation pada screen manapun.

---

### DEV-CRIT-02 — User Avatar / Profile Icon — ✅ RESOLVED

**Status Round 3:** Avatar telah **dihapus** dari seluruh screen final.
Top app bar pada ketiga screen sekarang hanya berisi `arrow_back` + title
"Tanda Tangan":

- `workspace_empty_final_v1.0` ✅
- `workspace_active_final_v1.0` ✅
- `save_dialog_final_v1.0` ✅
- `main_menu_final_v1.0` ✅

---

### DEV-CRIT-03 — Hamburger Menu — ✅ RESOLVED

**Status Round 3:** Hamburger menu dan desktop navigation links telah
**dihapus** dari `save_dialog_final_v1.0`. Top app bar sekarang hanya
berisi `arrow_back` + title "Tanda Tangan" — konsisten dengan
workspace screens.

---

### DEV-CRIT-04 — Fitur "History" dan "Settings" — ✅ RESOLVED

**Status:** Card "Recent Files" dan "Workspace Status" telah **dihapus**
dari `main_menu_v1.0_final`. Main menu sekarang memiliki layout yang sesuai
spec: Hero Card → Primary Action Card ("Buat Tanda Tangan") → Support Cards
(Bantuan + Tentang Aplikasi).



---

### DEV-CRIT-05 — Eraser Tool dan Floating Toolbar — ✅ RESOLVED

**Status:** Floating toolbar dan eraser tool telah **dihapus** dari
`workspace_active_revised`. Terdapat komentar HTML eksplisit:
`<!-- Floating Toolbar removed as per DEV-CRIT-05 -->`. Action row sekarang
berada di posisi yang benar (di bawah Top App Bar) dengan tiga aksi:
**Ganti Warna**, **Simpan**, **Hapus**.

---

### DEV-CRIT-06 — Inkonsistensi Internal Navigasi — ✅ RESOLVED

**Status:** Tertangkap oleh resolusi DEV-CRIT-01. Karena bottom navigation
sudah dihapus dari semua screen, inkonsistensi antar-screen tidak lagi ada.

---

## 4. Status Deviasi Medium 🟡 — Review Round 2

### DEV-MED-01 — Tombol "Pelajari Fitur" — ✅ RESOLVED

**Status:** `main_menu_v1.0_final` sekarang hanya menampilkan satu CTA:
**"Mulai Sekarang"**. Tombol "Pelajari Fitur" telah dihapus.

---

### DEV-MED-02 — Warna Preset Baseline Kotlin — ✅ RESOLVED

**Status:** `color_picker_baseline_parity` sekarang memiliki **22 warna yang
benar** dengan urutan sesuai `Konstans.INT_KODE_WARNA`. Setiap warna memiliki
komentar HTML yang mengidentifikasi nama warna. Pemetaan warna:

| No  | Nama            | Hex di Mockup | Status |
| --- | --------------- | ------------- | ------ |
| 1   | Hitam           | `#000000`     | ✅      |
| 2   | Abu Muda        | `#BDBDBD`     | ✅      |
| 3   | Merah           | `#F44336`     | ✅      |
| 4   | Pink            | `#E91E63`     | ✅      |
| 5   | Ungu Muda       | `#BA68C8`     | ✅      |
| 6   | Ungu Tua        | `#7B1FA2`     | ✅      |
| 7   | Indigo          | `#3F51B5`     | ✅      |
| 8   | Biru Tua        | `#1976D2`     | ✅      |
| 9   | Biru Muda       | `#03A9F4`     | ✅      |
| 10  | Cyan            | `#00BCD4`     | ✅      |
| 11  | Teal            | `#009688`     | ✅      |
| 12  | Hijau Tua       | `#388E3C`     | ✅      |
| 13  | Hijau Muda      | `#8BC34A`     | ✅      |
| 14  | Hijau Lemon     | `#CDDC39`     | ✅      |
| 15  | Kuning          | `#FFEB3B`     | ✅      |
| 16  | Amber           | `#FFC107`     | ✅      |
| 17  | Orange          | `#FF9800`     | ✅      |
| 18  | Orange Tua      | `#F57C00`     | ✅      |
| 19  | Coklat          | `#795548`     | ✅      |
| 20  | Abu Gelap       | `#616161`     | ✅      |
| 21  | Biru Abu Gelap  | `#455A64`     | ✅      |
| 22  | Biru Abu Terang | `#90A4AE`     | ✅      |

Presentasi visual (circle, spacing, checkmark, "Tutup" button) sangat baik.

---

### DEV-MED-03 — Layout Action Row Workspace — ✅ RESOLVED

**Status:** Kedua workspace screen sekarang memiliki **action row horizontal**
di bawah Top App Bar:

- `workspace_empty_revised`: [Ganti Warna] [Simpan (disabled)] [Hapus (disabled)]
- `workspace_active_revised`: [Ganti Warna] [Simpan] [Hapus]

Simpan mendapat emphasis visual (gradient background) yang tepat. Semua aksi
berada di satu baris. Sesuai Workspace Action Layout Contract.

---

### DEV-MED-04 — FAB di Workspace — ✅ RESOLVED

**Status:** FAB oranye telah **dihapus** dari `workspace_empty_revised`.
Terdapat komentar HTML: `<!-- DEV-MED-04: Removed orange FAB from this position -->`.

---

### DEV-MED-05 — "Hubungi Tim Atelier" di Help Sheet — ✅ RESOLVED

**Status:** Link "Hubungi Tim Atelier" telah **dihapus** dari footer
`help_sheet_revised`. Footer sekarang hanya berisi tombol "Tutup" terpusat.

---

### DEV-MED-06 — Card "Recent Files" dan "Workspace Status" — ✅ RESOLVED

**Status:** Tertangkap oleh resolusi DEV-CRIT-04. Card-card tersebut sudah
tidak ada di `main_menu_v1.0_final`.

---

## 5. Status Deviasi Low / Kosmetik 🟢 — Review Round 3

### DEV-LOW-01 — Inkonsistensi Bahasa (EN vs ID) — ✅ RESOLVED

**Status Round 3:** Seluruh teks EN yang dilaporkan pada Round 2 telah
diganti ke Bahasa Indonesia:

- `workspace_empty_final_v1.0`: Heading "**Ruang Kerja**" ✅ (sebelumnya "Workspace")
- `main_menu_final_v1.0`: "...lingkungan kerja yang **cerah** dan elegan" ✅ (sebelumnya "sun-drenched")
- `about_app_final_v1.0`: Pills: "**100% Privasi Terjaga**", "**Siap Offline**", "**Performa Tinggi**" ✅

**Catatan minor:** `help_sheet_final_v1.0` step 1 masih menggunakan
"Buka workspace" (campuran ID/EN). Ini sangat minor dan tidak memblokir.

---

### DEV-LOW-02 — Versi Aplikasi — ✅ RESOLVED

**Status Round 3:** Hero badge di `main_menu_final_v1.0` sekarang
menampilkan **"Editorial Utility v1.0"** ✅ (sebelumnya v1.1).
`about_app_final_v1.0` juga sudah **"v1.0 (Flutter Migration)"** ✅.

---

### DEV-LOW-03 — Footer "Digital Atelier Presence" di Splash — ✅ ACCEPTABLE

**Status:** Masih ada di `splash_screen_revised`. Bersifat opsional.

---

### DEV-LOW-04 — Help Icon di Top Bar Header — ✅ RESOLVED

**Status:** Sudah tidak ada.

---

## 6. Aspek yang Sudah Sesuai Spec ✅

Berikut adalah elemen desain yang sudah **tepat sesuai spec** dan harus
dipertahankan (diperluas pada Round 2):

| No  | Area                                                       | Referensi Spec               | Baru R2 |
| --- | ---------------------------------------------------------- | ---------------------------- | ------- |
| 1   | Splash: logo + title + loading indicator                   | Wireframe SplashPage         |         |
| 2   | Main Menu hub: CTA + card Bantuan + Tentang                | REQ-FLW-002                  |         |
| 3   | Color Picker sebagai Bottom Sheet                          | GUD-FLW-001                  |         |
| 4   | Help sebagai Bottom Sheet                                  | GUD-FLW-001                  |         |
| 5   | About sebagai Bottom Sheet                                 | GUD-FLW-001                  |         |
| 6   | Save dialog sebagai Bottom Sheet                           | Wireframe SaveSignatureSheet |         |
| 7   | 22 warna preset **dengan urutan dan warna baseline benar** | REQ-CAN-014                  | ✅ R2    |
| 8   | JPG/PNG radio selection — JPG sebagai default              | Save Form Contract           |         |
| 9   | Input filename dengan placeholder "Tanda Tangan Saya"      | Save Form Contract           |         |
| 10  | Canvas sebagai elemen paling dominan                       | REQ-VIS-004                  |         |
| 11  | Placeholder icon pada empty state workspace                | REQ-CAN-002, AC-CAN-001      |         |
| 12  | Save & Clear disabled (opacity-30) pada empty state        | REQ-CAN-003                  |         |
| 13  | Help steps: 4 langkah (buka → gambar → warna → simpan)     | Wireframe HelpSheet          |         |
| 14  | Color token system Material 3                              | REQ-VIS-012                  |         |
| 15  | Typography: Manrope (display) + Inter (body)               | DESIGN.md                    |         |
| 16  | Tombol "Tutup" pada Color Picker, Help, dan About          | Wireframe spec               |         |
| 17  | Portrait-only layout                                       | REQ-VIS-007, CON-VIS-003     |         |
| 18  | Tombol "Batal" dan "Simpan" pada Save Sheet                | Wireframe SaveSignatureSheet |         |
| 19  | **Tidak ada bottom navigation** pada semua screen          | CON-VIS-002                  | ✅ R2    |
| 20  | **Tidak ada eraser tool/floating toolbar**                 | REQ-CAN-005                  | ✅ R2    |
| 21  | **Tidak ada FAB** pada workspace                           | Wireframe spec               | ✅ R2    |
| 22  | **Action row horizontal** di bawah app bar                 | Section 4.3 Contract         | ✅ R2    |
| 23  | **Tidak ada "Pelajari Fitur"** button                      | CON-FLW-001                  | ✅ R2    |
| 24  | **Tidak ada "Hubungi Tim Atelier"** di help                | PRD scope                    | ✅ R2    |
| 25  | **About app versi v1.0**                                   | PRD                          | ✅ R2    |
| 26  | **Inline status region** di bawah canvas (active state)    | Section 4.7                  | ✅ R2    |

---

## 7. Temuan Baru Round 2 — Status Round 3

### DEV-NEW-01 — `save_dialog` Belum Direvisi — ✅ RESOLVED

`save_dialog_final_v1.0` telah direvisi secara menyeluruh. Hamburger menu,
user avatar, desktop nav links, dan konten background lama semuanya telah
**dihapus**. Top app bar sekarang: **[Back] + "Tanda Tangan"**.

---

### DEV-NEW-02 — Heading "Workspace" EN — ✅ RESOLVED

`workspace_empty_final_v1.0` sekarang menggunakan heading **"Ruang Kerja"**.

---

### DEV-NEW-03 — Hero Badge "v1.1" — ✅ RESOLVED

`main_menu_final_v1.0` sekarang menampilkan **"Editorial Utility v1.0"**.

---

### DEV-NEW-04 — Feature Pills EN — ✅ RESOLVED

`about_app_final_v1.0` sekarang menampilkan pills dalam Bahasa Indonesia:
"100% Privasi Terjaga", "Siap Offline", "Performa Tinggi".

---

## 8. Catatan Design System "Digital Atelier"

Catatan ini tidak berubah dari Round 1. Design system tetap
**direkomendasikan untuk diadopsi**.

### Yang boleh diadopsi sepenuhnya

- Color system Material 3 (primary `#005232`, secondary `#a43c12`)
- Typography system: Manrope untuk display/headline, Inter untuk body/label
- Tonal Layering (background shifts tanpa hard border)
- Glassmorphism untuk surface overlay (sheet, dialog)
- Soft shadow approach (elevasi ringan)
- Rounded corners dengan radius xl
- "No-Line Rule" untuk pemisah antar section

### Yang perlu perhatian khusus

- **Warna preset tanda tangan** telah diperbaiki ✅ — sekarang mengikuti
  baseline Kotlin `Konstans.INT_KODE_WARNA`.
- **Scope navigasi** sudah diperbaiki ✅ — bottom nav dan fitur di luar
  scope telah dihapus dari mayoritas screen.

---

## 9. Matriks Aksi — Status Final Round 3

### Seluruh Item — Status Akhir

| ID          | Severity | Aksi                                         | R2  | R3  |
| ----------- | -------- | -------------------------------------------- | --- | --- |
| DEV-CRIT-01 | 🔴        | Hapus bottom navigation bar                  | ✅   | ✅   |
| DEV-CRIT-02 | 🔴        | Hapus user avatar/profile icon               | ⚠️   | ✅   |
| DEV-CRIT-03 | 🔴        | Ganti hamburger ke Top App Bar               | ⚠️   | ✅   |
| DEV-CRIT-04 | 🔴        | Hapus card Recent Files & Workspace Status   | ✅   | ✅   |
| DEV-CRIT-05 | 🔴        | Hapus eraser tool & floating toolbar         | ✅   | ✅   |
| DEV-CRIT-06 | 🔴        | Tertangkap oleh CRIT-01                      | ✅   | ✅   |
| DEV-MED-01  | 🟡        | Hapus tombol "Pelajari Fitur"                | ✅   | ✅   |
| DEV-MED-02  | 🟡        | Koreksi 22 warna ke baseline Kotlin          | ✅   | ✅   |
| DEV-MED-03  | 🟡        | Selaraskan action row ke spec                | ✅   | ✅   |
| DEV-MED-04  | 🟡        | Hapus FAB oranye                             | ✅   | ✅   |
| DEV-MED-05  | 🟡        | Hapus link "Hubungi Tim Atelier"             | ✅   | ✅   |
| DEV-MED-06  | 🟡        | Tertangkap oleh CRIT-04                      | ✅   | ✅   |
| DEV-LOW-01  | 🟢        | Ganti teks EN ke Bahasa Indonesia            | ⚠️   | ✅   |
| DEV-LOW-02  | 🟢        | Koreksi versi v1.1 → v1.0                    | ⚠️   | ✅   |
| DEV-LOW-03  | 🟢        | Footer "Digital Atelier Presence" — opsional | ✅   | ✅   |
| DEV-LOW-04  | 🟢        | Hapus help icon di header sheet              | ✅   | ✅   |
| DEV-NEW-01  | 🟡        | Revisi save_dialog secara menyeluruh         | ⬜   | ✅   |
| DEV-NEW-02  | 🟢        | Ganti heading "Workspace" → "Ruang Kerja"    | ⬜   | ✅   |
| DEV-NEW-03  | 🟢        | Koreksi hero badge v1.1 → v1.0               | ⬜   | ✅   |
| DEV-NEW-04  | 🟢        | Ganti feature pills EN → ID                  | ⬜   | ✅   |

---

## 10. Langkah Selanjutnya

**Mockup telah di-APPROVE pada Review Round 3 (28 Maret 2026).**

```text
[✅ COMPLETED] Tim UI/UX Designer
  - Seluruh 20 item revisi telah diselesaikan
  - File final ditandai dengan sufiks _final_v1.0

[✅ COMPLETED] Tim Spec / Architect  
  - Cross-check Round 3 selesai — semua item terverifikasi
  - Status: APPROVED

[→ NEXT] Tim Dev / Implementation Architect
  - Mulai fase Planning berdasarkan mockup yang sudah approved
  - Gunakan file _final_v1.0 sebagai referensi implementasi UI
```

**Catatan minor yang tidak memblokir:**

- `help_sheet_final_v1.0` step 1 masih menggunakan "Buka workspace"
  (campuran ID/EN). Dapat disesuaikan saat implementasi.

---

## 11. Peta Referensi Mockup ke Spec (Per Screen)

Tabel ini memetakan setiap mockup final ke section spec yang paling relevan
sebagai panduan bagi Implementation Architect dan Developer saat fase Planning.

### Splash Screen

| Aspek                            | Referensi Spec                                   | Section                    |
| -------------------------------- | ------------------------------------------------ | -------------------------- |
| Layout: logo, title, loading bar | `spec-design-visual-direction-and-wireframes.md` | §4.6 SplashPage            |
| Constraint: portrait-only        | `spec-design-visual-direction-and-wireframes.md` | REQ-VIS-007, CON-VIS-003   |
| Token warna & tipografi          | `spec-design-visual-direction-and-wireframes.md` | §4.2 Design Token Contract |

---

### Main Menu

| Aspek                                              | Referensi Spec                                   | Section                             |
| -------------------------------------------------- | ------------------------------------------------ | ----------------------------------- |
| Layout: Hero + Primary Action Card + Support Cards | `spec-design-visual-direction-and-wireframes.md` | §4.6 MainMenuPage                   |
| Navigasi ke Workspace                              | `spec-design-feature-parity-and-user-flows.md`   | §4.1 Surface Inventory, REQ-FLW-002 |
| Satu CTA dominan "Mulai"                           | `spec-design-visual-direction-and-wireframes.md` | CON-FLW-001                         |
| Scope: tidak ada History/Settings/Avatar           | `spec-design-feature-parity-and-user-flows.md`   | §3 Requirements (Non-goals)         |

---

### Workspace — Empty State

| Aspek                                        | Referensi Spec                                   | Section                                                                  |
| -------------------------------------------- | ------------------------------------------------ | ------------------------------------------------------------------------ |
| Layout: Top App Bar + Action Row + Canvas    | `spec-design-visual-direction-and-wireframes.md` | §4.3 Workspace Action Layout Contract, §4.6 SignatureWorkspacePage Empty |
| Canvas empty state (placeholder icon + teks) | `spec-design-signature-canvas-and-export.md`     | §4.1 Canvas Contract, REQ-CAN-002                                        |
| Simpan & Hapus disabled saat canvas kosong   | `spec-design-signature-canvas-and-export.md`     | REQ-CAN-003                                                              |
| Ganti Warna enabled sejak awal               | `spec-design-signature-canvas-and-export.md`     | §4.2 Color Contract                                                      |
| Responsive container                         | `spec-design-visual-direction-and-wireframes.md` | §4.4 Responsive Container Contract                                       |

---

### Workspace — Active/Dirty State

| Aspek                                                   | Referensi Spec                                   | Section                                 |
| ------------------------------------------------------- | ------------------------------------------------ | --------------------------------------- |
| Layout: Top App Bar + Action Row + Canvas aktif         | `spec-design-visual-direction-and-wireframes.md` | §4.3, §4.6 SignatureWorkspacePage Dirty |
| Inline Status Region ("Canvas aktif — Siap menangkap.") | `spec-design-visual-direction-and-wireframes.md` | §4.7 Visual State and Feedback Contract |
| Stroke rendering di canvas                              | `spec-design-signature-canvas-and-export.md`     | §4.1 Canvas Contract, REQ-CAN-001       |
| Semua aksi aktif (Simpan, Hapus, Ganti Warna)           | `spec-design-feature-parity-and-user-flows.md`   | §4.2 Workspace State Contract           |
| Flow: aksi Clear, aksi Save                             | `spec-design-feature-parity-and-user-flows.md`   | REQ-CAN-003, REQ-CAN-004                |
| Tidak ada undo/redo/eraser                              | `spec-design-signature-canvas-and-export.md`     | REQ-CAN-005                             |

---

### Color Picker Sheet

| Aspek                                              | Referensi Spec                                   | Section                          |
| -------------------------------------------------- | ------------------------------------------------ | -------------------------------- |
| Layout: Bottom Sheet + grid 22 warna + "Tutup"     | `spec-design-visual-direction-and-wireframes.md` | §4.6 ColorPickerSheet            |
| 22 warna baseline sesuai `Konstans.INT_KODE_WARNA` | `spec-design-signature-canvas-and-export.md`     | §4.2 Color Contract, REQ-CAN-014 |
| Warna berlaku untuk goresan berikutnya             | `spec-design-signature-canvas-and-export.md`     | §4.2 Color Contract              |
| Ditampilkan sebagai Modal Bottom Sheet             | `spec-design-feature-parity-and-user-flows.md`   | GUD-FLW-001                      |

---

### Save Dialog Sheet

| Aspek                                                 | Referensi Spec                                             | Section                           |
| ----------------------------------------------------- | ---------------------------------------------------------- | --------------------------------- |
| Layout: Bottom Sheet + filename input + JPG/PNG radio | `spec-design-visual-direction-and-wireframes.md`           | §4.6 SaveSignatureSheet           |
| Form contract (placeholder, format default JPG)       | `spec-design-signature-canvas-and-export.md`               | §4.3 Save Form Contract           |
| File name rules (validasi, sanitasi)                  | `spec-design-signature-canvas-and-export.md`               | §4.4 File Name Contract           |
| Export contract (JPG latar putih, PNG transparan)     | `spec-design-signature-canvas-and-export.md`               | §4.5 Export Contract              |
| MediaStore, permission on-demand saat save            | `spec-infrastructure-android-storage-media-permissions.md` | §MediaStore, §Permission Strategy |
| Ditampilkan sebagai Modal Bottom Sheet                | `spec-design-feature-parity-and-user-flows.md`             | GUD-FLW-001                       |

---

### Help Sheet

| Aspek                                              | Referensi Spec                                   | Section                        |
| -------------------------------------------------- | ------------------------------------------------ | ------------------------------ |
| Layout: Bottom Sheet + 4 langkah panduan + "Tutup" | `spec-design-visual-direction-and-wireframes.md` | §4.6 HelpSheet atau HelpDialog |
| Isi 4 langkah sesuai spec                          | `spec-design-visual-direction-and-wireframes.md` | §4.6 HelpSheet                 |
| Ditampilkan sebagai Modal Bottom Sheet             | `spec-design-feature-parity-and-user-flows.md`   | GUD-FLW-001                    |

---

### About Sheet

| Aspek                                                         | Referensi Spec                                   | Section                          |
| ------------------------------------------------------------- | ------------------------------------------------ | -------------------------------- |
| Layout: Bottom Sheet + identitas app + visi + pills + "Tutup" | `spec-design-visual-direction-and-wireframes.md` | §4.6 AboutSheet atau AboutDialog |
| Versi v1.0 (Flutter Migration)                                | PRD                                              | §1 Product Overview              |
| Scope: tidak ada akun, tidak ada sinkronisasi                 | `spec-design-feature-parity-and-user-flows.md`   | §3 Requirements (Non-goals)      |
| Ditampilkan sebagai Modal Bottom Sheet                        | `spec-design-feature-parity-and-user-flows.md`   | GUD-FLW-001                      |

---

## 12. Referensi Spec Terkait

- [PRD: Migrasi Flutter Android](../docs/prd-draft-migrasi-kotlin-ke-flutter.md)
- [Spec: Visual Direction and Wireframes](../spec/design/spec-design-visual-direction-and-wireframes.md)
- [Spec: Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec: Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md)
- [Spec: Architecture Flutter Android](../spec/architecture/spec-architecture-flutter-android-target.md)
