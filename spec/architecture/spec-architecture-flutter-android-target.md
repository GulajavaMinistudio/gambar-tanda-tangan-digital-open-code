---
title: Flutter Android Target Architecture for Signature App Migration
version: 1.3-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - architecture
  - flutter
  - android
  - migration
  - signature-app
  - bloc
  - cubit
  - responsive
  - edge-to-edge
---

# Introduction

Dokumen ini menetapkan arsitektur target untuk migrasi aplikasi tanda tangan
digital dari Android native Kotlin ke Flutter Android. Fokus dokumen ini adalah
menetapkan batas lapisan, kontrak antarlapisan, kepemilikan state, strategi
responsive layout, dan aturan integrasi platform agar fase `Plan` dapat
diturunkan tanpa ambiguitas teknis.

## 1. Purpose & Scope

Spesifikasi ini ditujukan untuk tim product, planner, developer, dan QA yang
akan menurunkan PRD menjadi implementasi Flutter Android.

Scope dokumen ini mencakup:

- arsitektur lapisan target
- prinsip navigasi
- prinsip state management
- strategi responsive dan adaptive layout untuk smartphone dan tablet
- kontrak adapter platform Android
- implikasi `safe area`, `system insets`, dan `edge-to-edge`
- keputusan arsitektur yang harus dianggap sumber kebenaran saat planning

Dokumen ini tidak mendefinisikan rincian UI visual final per layar atau detail
copywriting UX.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Parity perilaku | Kesetaraan alur dan hasil utama yang dirasakan pengguna dibanding aplikasi Kotlin existing |
| Exact visual parity | Kesamaan tampilan pixel-per-pixel dengan aplikasi existing |
| Workspace | Halaman utama tempat pengguna menggambar tanda tangan |
| Gateway | Abstraksi aplikasi untuk layanan eksternal atau platform |
| MediaStore | Mekanisme Android untuk mendaftarkan media ke koleksi publik perangkat |
| Layered architecture | Pemisahan concern ke `presentation`, `application`, `domain`, dan `infrastructure` |
| BLoC | Business Logic Component pattern untuk memisahkan logika state dari widget UI |
| Cubit | Varian sederhana dari pola BLoC yang mengelola state melalui method berbasis intent tanpa event class terpisah |
| Responsive layout | Tata letak yang menyesuaikan constraint dan ukuran layar tanpa mengubah perilaku inti |
| Edge-to-edge | Pola tampilan Android modern di mana app dapat merender sampai area sistem bar dan wajib mengelola inset dengan benar |

## 3. Requirements, Constraints & Guidelines

- **REQ-ARC-001**: Implementasi v1 harus menargetkan `Flutter Android` saja.
- **REQ-ARC-002**: Arsitektur target harus menggunakan lapisan
  `presentation -> application -> domain -> infrastructure`.
- **REQ-ARC-003**: Semua interaksi permission, storage, media registration,
  dan layanan future-phase seperti telemetry harus diakses melalui gateway atau
  adapter, bukan langsung dari widget UI.
- **REQ-ARC-004**: Fitur workspace harus memisahkan state UI, rule bisnis,
  dan detail platform.
- **REQ-ARC-005**: Struktur flow utama harus tetap
  `Splash -> Main Menu -> Signature Workspace`.
- **REQ-ARC-006**: Exact visual parity tidak diwajibkan, tetapi parity
  perilaku flow inti harus dijaga.
- **REQ-ARC-007**: Workspace dan surface utama v1 harus tetap `portrait-only`
  pada smartphone dan tablet Android.
- **REQ-ARC-008**: Event bus tidak boleh dipakai pada target Flutter.
- **REQ-ARC-009**: State management resmi untuk aplikasi Flutter v1 harus
  menggunakan `BLoC Cubit` pada layer `presentation` untuk mengelola state UI
  dan state transisi fitur.
- **REQ-ARC-010**: Widget UI harus berinteraksi dengan use case aplikasi
  melalui `Cubit` atau adapter state yang setara, bukan mengelola orkestrasi
  flow kompleks langsung di widget.
- **REQ-ARC-011**: Layout utama untuk smartphone dan tablet harus memakai
  pendekatan responsive dan adaptive bawaan Flutter berbasis constraint, ukuran
  layar, dan breakpoint yang didefinisikan tim.
- **REQ-ARC-012**: `flutter_screenutil` hanya boleh dipakai sebagai helper
  terbatas untuk design token seperti font, spacing, radius, dan ukuran token UI
  lain yang setara.
- **REQ-ARC-013**: Surface utama harus aman terhadap `safe area`,
  `system insets`, dan perilaku `edge-to-edge` yang mengikuti default target SDK
  Flutter.
- **CON-ARC-001**: `domain` tidak boleh bergantung pada Flutter UI, Android
  native API, plugin platform, atau detail penyimpanan.
- **CON-ARC-002**: `presentation` tidak boleh memuat branch teknis per API
  level Android.
- **CON-ARC-003**: `application` hanya boleh berinteraksi dengan detail
  eksternal melalui abstraksi.
- **CON-ARC-004**: `minSdk` dan `targetSdk` mengikuti default Flutter
  framework, yaitu `flutter.minSdkVersion` dan `flutter.targetSdkVersion`, dan
  tidak diubah pada current planning cycle.
- **CON-ARC-005**: `flutter_screenutil` tidak boleh dijadikan fondasi utama
  untuk breakpoint, pembagian kolom, max width konten, atau penentuan struktur
  layout smartphone versus tablet.
- **GUD-ARC-001**: Gunakan constructor injection manual atau factory sederhana
  untuk menyediakan `Cubit`, gateway, dan use case.
- **GUD-ARC-002**: Penggunaan `BLoC Cubit` tidak otomatis mewajibkan container
  dependency injection pihak ketiga pada v1.
- **GUD-ARC-003**: Gunakan nama modul yang meneriakkan domain fitur, bukan nama
  framework.
- **GUD-ARC-004**: Gunakan `LayoutBuilder`, `MediaQuery.sizeOf`,
  `Expanded/Flexible`, `ConstrainedBox`, dan breakpoint lebar layar sebagai
  fondasi responsive layout.
- **GUD-ARC-005**: Batasi penggunaan `flutter_screenutil` pada helper token UI
  dan hindari scaling membabi buta untuk seluruh ukuran layout.
- **GUD-ARC-006**: Gunakan `SafeArea` atau strategi inset handling setara pada
  surface yang memuat aksi penting dan konten utama.

## 4. Interfaces & Data Contracts

### 4.1 Layer Contract

| Layer | Tanggung jawab | Dependensi yang diizinkan |
| --- | --- | --- |
| `presentation` | widget, halaman, dialog, binding state, `Cubit`, responsive composition, feedback | `application` |
| `application` | orkestrasi use case, mapping state, rule alur | `domain`, abstraksi gateway |
| `domain` | rule bisnis inti, value object, hasil bisnis | tidak bergantung ke luar |
| `infrastructure` | adapter Android, waktu, storage | implementasi kontrak untuk `application` |

### 4.2 Recommended Folder Structure

```text
lib/
  src/
    app/
      app.dart
      router.dart
      theme/
      responsive/
        breakpoints.dart
        layout_tokens.dart
    core/
      error/
      result/
      utils/
    features/
      splash/
        presentation/
          cubit/
      main_menu/
        presentation/
          cubit/
      signature_workspace/
        presentation/
          cubit/
          widgets/
        application/
        domain/
        infrastructure/
      help/
        presentation/
      about/
        presentation/
```

### 4.3 Gateway Contracts

| Interface | Tujuan |
| --- | --- |
| `PermissionGateway` | Memeriksa dan meminta permission hanya saat diperlukan |
| `MediaStorageGateway` | Menyimpan hasil ke koleksi gambar publik perangkat |
| `TimeProvider` | Menyediakan waktu untuk filename suffix dan timestamp |
| `FileNameSanitizer` | Menormalkan nama file dari input pengguna |

Catatan:

- `TelemetryGateway` tidak masuk current planning cycle dan hanya relevan pada
  future phase.

### 4.4 Required Application DTOs and State Contracts

| DTO atau state contract | Tujuan |
| --- | --- |
| `SaveSignatureRequest` | Membawa input simpan yang sudah divalidasi UI dasar |
| `SaveSignatureResponse` | Membawa hasil simpan sukses yang aman untuk UI |
| `SaveFailureReason` | Enum alasan gagal yang bisa dipetakan ke UX |
| `WorkspaceUiState` | Snapshot state UI workspace |
| `WorkspaceCubitState` | Bentuk state yang dikelola `Cubit` untuk kebutuhan rendering workspace |
| `ResponsiveBreakpoint` | Kontrak kategori lebar layar yang dipakai layout system |

## 5. Acceptance Criteria

- **AC-ARC-001**: Given aplikasi v1 dibangun, When fitur inti dijalankan,
  Then aplikasi hanya menargetkan Android dan tidak memerlukan flow iOS.
- **AC-ARC-002**: Given widget workspace membutuhkan operasi simpan, When
  proses simpan dipanggil, Then widget berinteraksi melalui `Cubit` dan use
  case aplikasi, serta tidak memanggil API Android storage secara langsung.
- **AC-ARC-003**: Given domain layer dibaca oleh reviewer, When dependensi
  dianalisis, Then tidak ada import ke Flutter UI, plugin platform, atau API
  Android native.
- **AC-ARC-004**: Given user berada di flow inti, When aplikasi dibuka, Then
  urutan route tetap `Splash -> Main Menu -> Signature Workspace`.
- **AC-ARC-005**: Given workspace dibuka pada v1 di smartphone atau tablet,
  When orientasi perangkat berubah, Then aplikasi tetap mempertahankan mode
  portrait-only dan tidak menyediakan landscape layout.
- **AC-ARC-006**: Given hasil simpan gagal, When error diteruskan ke UI, Then
  UI menerima kategori error terstruktur, bukan exception mentah.
- **AC-ARC-007**: Given feature state utama diimplementasikan, When reviewer
  memeriksa presentation layer, Then state utama dikelola melalui `Cubit` yang
  teridentifikasi jelas per fitur.
- **AC-ARC-008**: Given layar smartphone dan tablet diuji, When layout utama
  dirender, Then komposisi layout utama tetap responsif tanpa bergantung pada
  scaling global dari `flutter_screenutil`.
- **AC-ARC-009**: Given `flutter_screenutil` dipakai, When implementasi
  ditinjau, Then penggunaannya terbatas pada font, spacing, radius, atau token
  UI serupa.
- **AC-ARC-010**: Given aplikasi menargetkan default target SDK Flutter, When
  surface utama diuji, Then konten penting tetap aman terhadap `safe area`,
  `system insets`, dan perilaku `edge-to-edge` pada smartphone maupun tablet
  portrait.

## 6. Test Automation Strategy

- **Test Levels**: Unit, `Cubit` state test, widget, integration, manual UAT
- **Frameworks**: `flutter_test`, `bloc_test` untuk `Cubit`, integration test
  Flutter, dan automation CI yang dipilih tim pada fase planning
- **Test Data Management**: Gunakan data in-memory untuk domain dan application;
  gunakan adapter platform tiruan untuk widget dan integration test bila perlu
- **CI/CD Integration**: Planning harus menurunkan test lintas layer untuk
  gateway, use case, `Cubit`, responsive layout utama, dan safe area handling
  pada flow inti
- **Coverage Requirements**: Rule bisnis, error mapping, state transition,
  `Cubit` state emission, responsive behavior, dan inset handling utama harus
  memiliki coverage otomatis atau evidence review yang disetujui sebelum QA
  hardening
- **Performance Testing**: Startup time, save duration, dan UI responsiveness
  diverifikasi pada device referensi kelas menengah, smartphone besar, dan
  tablet Android referensi

## 7. Rationale & Context

Keputusan portrait-only dipertahankan secara eksplisit untuk menurunkan risiko
perubahan flow dan layout pada migrasi awal, termasuk pada tablet Android.

PRD mewajibkan parity perilaku tetapi tidak mewajibkan exact visual parity.
Karena itu, arsitektur perlu memisahkan concern secara tegas agar tim bisa
menyederhanakan implementasi lama tanpa mengubah hasil utama bagi pengguna.

Keputusan untuk memakai `BLoC Cubit`, tidak memakai `EventBus`, tidak meminta
permission terlalu awal, dan tidak menaruh branch Android API pada UI diambil
untuk menjaga state tetap terstruktur sekaligus mengurangi complexity leakage
pada migrasi dari aplikasi Kotlin existing.

Karena target SDK mengikuti default Flutter, perilaku `edge-to-edge` tidak
boleh dianggap implisit. Ia harus menjadi input planning UI dan QA sejak awal.

## 8. Dependencies & External Integrations

### External Systems

- **EXT-ARC-001**: Android OS runtime - menyediakan lifecycle, orientasi,
  system bars, dan akses sistem media

### Third-Party Services

- **SVC-ARC-001**: Tidak ada third-party service wajib pada current planning
  cycle; telemetry ditunda ke future phase

### Infrastructure Dependencies

- **INF-ARC-001**: Koleksi gambar publik perangkat - target akhir hasil simpan
- **INF-ARC-002**: Mekanisme permission runtime Android - digunakan hanya saat
  aksi simpan memang memerlukannya

### Data Dependencies

- **DAT-ARC-001**: Input nama file dari pengguna - harus dinormalisasi sebelum
  ditulis ke storage

### Technology Platform Dependencies

- **PLT-ARC-001**: Flutter Android runtime - platform target implementasi v1
- **PLT-ARC-002**: Library `flutter_bloc` atau ekosistem `BLoC/Cubit` yang
  kompatibel dengan arsitektur target
- **PLT-ARC-003**: `flutter_screenutil` boleh dipakai sebagai helper design
  token, tetapi bukan fondasi responsive layout utama
- **PLT-ARC-004**: Android SDK values mengikuti default Flutter, yaitu
  `flutter.minSdkVersion` dan `flutter.targetSdkVersion`

### Compliance Dependencies

- **COM-ARC-001**: Tidak ada kewajiban legal e-signature pada v1; aplikasi
  tidak boleh diklaim sebagai legal signing workflow

## 9. Validation Criteria

- Review dependensi memastikan aturan layer dipatuhi
- Planner dapat memetakan task per layer dan per `Cubit` tanpa ambiguitas
- QA dapat mengidentifikasi gateway dan `Cubit` mana yang perlu diuji
- Semua keputusan berstatus final, conditional, atau deferred tercatat eksplisit
- Implikasi `edge-to-edge` terlihat eksplisit sebagai input planning UI dan QA
- Batas penggunaan `flutter_screenutil` terlihat eksplisit dan bisa diaudit

## 10. Related Specifications / Further Reading

- [Spec Design Feature Parity and User Flows](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec Design Signature Canvas and Export](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-signature-canvas-and-export.md)
- [Spec Design Visual Direction and Wireframes](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-visual-direction-and-wireframes.md)
- [Spec Infrastructure Android Storage, Media, and Permissions](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md)
- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
