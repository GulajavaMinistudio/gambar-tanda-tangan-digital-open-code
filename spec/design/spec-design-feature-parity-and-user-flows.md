---
title: Feature Parity and User Flow Design for Flutter Migration
version: 1.2-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - design
  - parity
  - ux-flow
  - flutter
  - android
  - responsive
  - tablet
  - edge-to-edge
---

# Introduction

Dokumen ini menerjemahkan requirement PRD dan baseline perilaku aplikasi Kotlin
existing ke flow pengguna, surface aplikasi, keputusan parity, dan aturan UX
yang harus dijaga saat implementasi Flutter Android pada smartphone dan tablet.

## 1. Purpose & Scope

Tujuan utama dokumen ini adalah menjadi sumber kebenaran untuk:

- flow layar target
- definisi parity perilaku versus visual
- state dan affordance utama per surface
- keputusan perubahan yang disengaja dari baseline existing
- target responsive behavior untuk smartphone dan tablet Android
- implikasi `safe area`, `system insets`, dan `edge-to-edge`

Dokumen ini tidak merinci kontrak storage teknis ataupun detail rasterisasi
canvas; dua area tersebut dibahas pada spec lain.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Surface | Halaman, dialog, sheet, atau modal yang dilihat pengguna |
| Affordance | Elemen UI yang memberi tahu aksi apa yang bisa dilakukan pengguna |
| Behavioral parity | Kesetaraan alur, hasil, dan timing interaksi inti |
| Visual parity | Kesetaraan visual antarmuka |
| Dirty state | State saat canvas sudah memiliki minimal satu goresan |
| Empty state | State saat canvas belum memiliki goresan |
| Responsive surface | Surface yang tetap terbaca, proporsional, dan operasional pada smartphone maupun tablet |
| Edge-to-edge | Perilaku Android modern yang menuntut layout menghormati area sistem dan gesture insets |

## 3. Requirements, Constraints & Guidelines

- **REQ-FLW-001**: Flow inti v1 harus tetap
  `Launcher -> Splash -> Main Menu -> Signature Workspace -> Save`.
- **REQ-FLW-002**: Main menu harus tetap menjadi hub utama untuk masuk ke
  workspace, help, dan about.
- **REQ-FLW-003**: Permission tidak boleh diminta pada saat aplikasi dibuka
  atau saat user baru masuk ke workspace.
- **REQ-FLW-004**: Permission hanya boleh diminta saat user benar-benar
  mengeksekusi aksi simpan dan OS memang memerlukannya.
- **REQ-FLW-005**: Save action hanya boleh tersedia saat canvas berada pada
  `dirty state`.
- **REQ-FLW-006**: Setelah save sukses, canvas harus tetap dipertahankan sampai
  user memilih clear atau keluar sendiri.
- **REQ-FLW-007**: Help dan about harus dapat diakses dari main menu tanpa
  memengaruhi workspace state.
- **REQ-FLW-008**: Exact visual parity tidak diwajibkan.
- **REQ-FLW-009**: Struktur flow dan affordance utama harus setara atau lebih
  baik dari aplikasi existing.
- **REQ-FLW-010**: Surface utama harus tetap usable, terbaca, dan proporsional
  pada Android smartphone dan tablet dalam orientasi portrait.
- **REQ-FLW-011**: Surface utama harus aman terhadap `safe area`,
  `system insets`, dan perilaku `edge-to-edge` yang mengikuti default target SDK
  Flutter.
- **CON-FLW-001**: Visual redesign tidak boleh membuat flow utama lebih panjang
  dari baseline existing tanpa alasan bisnis yang disetujui.
- **CON-FLW-002**: Perubahan perilaku yang disengaja harus tercatat eksplisit
  di dokumen ini dan tetap konsisten dengan spec lain.
- **CON-FLW-003**: `flutter_screenutil` tidak boleh dijadikan dasar untuk
  menentukan breakpoint atau struktur layout antar-device.
- **GUD-FLW-001**: Gunakan surface ringan seperti dialog, sheet, atau modal
  untuk help, about, color picker, dan save form bila cukup.
- **GUD-FLW-002**: Gunakan wording feedback yang langsung menyebut konteks aksi,
  misalnya simpan berhasil atau simpan gagal.
- **GUD-FLW-003**: Batasi lebar konten pada tablet bila diperlukan agar form dan
  pesan tidak membentang terlalu lebar.
- **GUD-FLW-004**: Gunakan `SafeArea` atau strategi inset handling setara untuk
  menempatkan app bar, action row, dan pesan penting.

## 4. Interfaces & Data Contracts

### 4.1 Surface Inventory

| Surface existing | Target Flutter | Jenis parity | Status keputusan |
| --- | --- | --- | --- |
| `LoadingSplashActivity` | `SplashPage` | Behavioral parity | Final |
| `MainMenuActivity` | `MainMenuPage` | Behavioral parity | Final |
| `DialogBantuanAplikasi` | `HelpSheet` atau `HelpDialog` | Functional parity | Final |
| `DialogTentangAplikasi` | `AboutSheet` atau `AboutDialog` | Functional parity | Final |
| `TandaTanganActivity` | `SignatureWorkspacePage` | Core parity | Final |
| `DialogPilihWarna` | `ColorPickerSheet` | Functional parity | Final |
| `DialogIsiNamaSimpanTTD` | `SaveSignatureSheet` | Core parity | Final |
| `TTD-014 telemetry` | Future phase | Deferred dari current planning cycle | Deferred |

### 4.2 Workspace State Contract

| State | Kondisi | Elemen wajib | Aksi aktif |
| --- | --- | --- | --- |
| `empty` | belum ada goresan | placeholder, canvas kosong | ganti warna aktif; simpan dan clear nonaktif |
| `dirty` | sudah ada minimal satu goresan | canvas terisi, placeholder hilang | simpan, clear, dan ganti warna aktif |
| `saveDialogOpen` | sheet simpan terbuka | input nama file, pilihan format | validasi input aktif |
| `saving` | proses simpan sedang berjalan | indikator progres | double submit nonaktif |
| `saveSuccess` | simpan selesai | konfirmasi sukses | canvas tetap tersedia |
| `saveFailure` | simpan gagal | pesan gagal jelas | retry dimungkinkan |

### 4.3 Responsive Surface Contract

| Surface | Smartphone expectation | Tablet expectation |
| --- | --- | --- |
| Main Menu | tombol utama mudah dijangkau dan tidak overflow dalam portrait | konten tetap terpusat atau proporsional dalam portrait, tidak membentang berlebihan |
| Signature Workspace | canvas dominan dan aksi utama terlihat jelas dalam portrait | canvas tetap dominan dengan area aksi yang tetap terbaca dan proporsional dalam portrait |
| Save Sheet | input dan pilihan format nyaman dipakai layar sempit dalam portrait | lebar form dibatasi agar tidak terlalu melebar dalam portrait |
| Help/About | tetap ringkas dan mudah dibaca dalam portrait | tetap ringkas dengan lebar konten terkontrol dalam portrait |

## 5. Acceptance Criteria

- **AC-FLW-001**: Given aplikasi dibuka normal, When startup selesai, Then
  splash tampil singkat dan user masuk ke main menu tanpa onboarding wajib.
- **AC-FLW-002**: Given user berada di main menu, When user memilih buat tanda
  tangan, Then user masuk ke workspace tanpa request permission dini.
- **AC-FLW-003**: Given workspace masih kosong, When user melihat halaman,
  Then placeholder terlihat dan aksi simpan nonaktif.
- **AC-FLW-004**: Given user membuat goresan pertama, When canvas berubah ke
  dirty state, Then placeholder hilang dan aksi simpan serta clear aktif.
- **AC-FLW-005**: Given user membuka save sheet, When nama file kosong, Then
  proses simpan ditolak dan feedback validasi muncul.
- **AC-FLW-006**: Given user menekan simpan, When OS memerlukan permission,
  Then permission diminta pada saat itu, bukan sebelumnya.
- **AC-FLW-007**: Given save sukses, When feedback ditampilkan, Then canvas
  tetap dipertahankan dan user tidak kehilangan hasil secara tiba-tiba.
- **AC-FLW-008**: Given save gagal, When feedback gagal ditampilkan, Then
  canvas tetap ada dan user dapat mencoba lagi.
- **AC-FLW-009**: Given user membuka help atau about, When surface ditutup,
  Then flow utama tidak berubah dan workspace state tidak ikut termutasi.
- **AC-FLW-010**: Given surface utama diuji pada smartphone dan tablet dalam
  orientasi portrait, When layout dirender, Then tidak ada overflow kritis,
  ukuran konten tetap wajar, dan aplikasi tidak menyediakan landscape layout.
- **AC-FLW-011**: Given `flutter_screenutil` dipakai, When implementasi UI
  ditinjau, Then penggunaannya terbatas pada token presentasional, bukan dasar
  layout adaptive antar-device.
- **AC-FLW-012**: Given aplikasi menargetkan default target SDK Flutter, When
  surface utama diuji, Then konten utama tetap aman terhadap `safe area`,
  `system insets`, dan perilaku `edge-to-edge`.

## 6. Rationale & Context

PRD menekankan parity perilaku dan eksplisit menyebut bahwa exact visual parity
bukan target wajib. Karena itu, dokumen ini memisahkan hal yang harus sama
secara UX dari hal yang boleh diperbaiki secara presentasi visual.

Perubahan terbesar yang disengaja dibanding baseline Kotlin existing adalah:

- request permission dipindah ke saat save benar-benar dieksekusi
- canvas tidak lagi auto-reset setelah save sukses
- target UI diperluas agar tetap proporsional pada smartphone dan tablet tanpa
  mengubah orientasi dasar portrait
- target layout dipastikan aman terhadap `edge-to-edge` dan `system insets`

Telemetry sengaja ditunda dan tidak menjadi input planning saat ini.

## 7. Validation Criteria

- Semua `TTD-001` sampai `TTD-013` memiliki pemetaan surface yang jelas
- `TTD-014` ditandai sebagai deferred, bukan gate planning saat ini
- Tidak ada konflik wording tentang permission timing, post-save behavior, dan
  status telemetry yang ditunda
- Tidak ada kontradiksi dengan dokumen visual direction and wireframes
- Implikasi `edge-to-edge` dan `safe area` terlihat eksplisit sebagai input
  planning UI
- Planner dapat memetakan flow ke task UI dan task application tanpa asumsi
  baru

## 8. Related Specifications / Further Reading

- [Spec Design Signature Canvas and Export](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-signature-canvas-and-export.md)
- [Spec Design Visual Direction and Wireframes](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-visual-direction-and-wireframes.md)
- [Spec Infrastructure Android Storage, Media, and Permissions](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md)
- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
