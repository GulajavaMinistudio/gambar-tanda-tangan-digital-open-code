---
title: Visual Direction and Wireframes for Flutter Migration
version: 1.1-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - design
  - visual
  - wireframe
  - flutter
  - android
  - responsive
  - portrait
---

# Introduction

Dokumen ini menetapkan arah visual modernisasi v1 dan wireframe Markdown
untuk surface utama aplikasi Flutter Android. Dokumen ini menjadi acuan visual
resmi pada fase `Specification` tanpa mengubah keputusan bahwa parity perilaku
lebih penting daripada exact visual parity.

## 1. Purpose & Scope

Dokumen ini menjadi sumber kebenaran untuk:

- arah visual modernisasi v1
- continuity cue yang dipertahankan dari aplikasi Kotlin existing
- struktur layout utama per surface
- wireframe Markdown untuk smartphone dan tablet Android
- state visual utama pada workspace dan save flow
- design token visual tingkat tinggi yang dibutuhkan planner dan developer UI

Dokumen ini tidak menetapkan hi-fi mockup pixel-perfect, nilai hex final,
detail animasi, atau keputusan widget Flutter level implementasi.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Visual modernization | Pembaruan bahasa visual agar terasa lebih modern tanpa mengubah flow inti |
| Wireframe Markdown | Representasi struktur layar berbasis teks yang cukup rinci untuk menjadi acuan implementasi |
| Continuity cue | Elemen visual yang dipertahankan agar produk tetap terasa familiar bagi pengguna lama |
| Hero header | Area visual utama di bagian atas layar yang memberi konteks halaman |
| Surface container | Wadah visual utama seperti card, sheet, atau dialog |
| Action prominence | Tingkat penekanan visual pada aksi utama dibanding aksi sekunder |
| Responsive container | Kontainer yang menyesuaikan lebar layar tanpa mengubah perilaku inti |
| Design token | Nilai atau role visual yang dipakai berulang seperti spacing, radius, dan typography |

## 3. Requirements, Constraints & Guidelines

- **REQ-VIS-001**: Visual Flutter v1 harus dimodernisasi dibanding baseline
  Kotlin existing, tetapi tetap mempertahankan parity perilaku flow inti.
- **REQ-VIS-002**: Arah visual harus tetap terasa sebagai aplikasi utilitas
  ringan, cepat, dan mudah dipahami, bukan aplikasi multi-step atau dashboard.
- **REQ-VIS-003**: Main menu harus tetap menjadi hub utama dengan satu area
  hero yang memberi konteks dan kumpulan entry action yang mudah dipindai.
- **REQ-VIS-004**: Signature workspace harus menempatkan canvas sebagai elemen
  visual paling dominan pada layar.
- **REQ-VIS-005**: Empty state dan dirty state workspace harus terlihat berbeda
  secara jelas bahkan sebelum pengguna membaca teks bantuan.
- **REQ-VIS-006**: Save surface harus tetap sederhana dan hanya menonjolkan dua
  input inti: nama file dan pilihan format.
- **REQ-VIS-007**: Semua surface utama v1 harus dirancang untuk smartphone dan
  tablet Android dalam orientasi `portrait-only`.
- **REQ-VIS-008**: Tablet portrait harus memakai konten yang dibatasi lebar dan
  dipusatkan, bukan layout dua kolom atau bentangan penuh tanpa kontrol.
- **REQ-VIS-009**: `flutter_screenutil` hanya boleh dipakai sebagai helper
  token visual terbatas untuk skala font, spacing, radius, dan token sejenis.
- **REQ-VIS-010**: Modernisasi visual harus mempertahankan continuity cue dari
  baseline existing berupa nuansa hero ilustratif, metafora placeholder pensil,
  entry action berbasis card, dan affordance aksi utama yang mudah ditemukan.
- **REQ-VIS-011**: Help dan About harus tampil lebih ringan dari workspace dan
  jelas terbaca sebagai surface informasi sekunder.
- **REQ-VIS-012**: Bahasa visual v1 harus selaras dengan prinsip Material 3
  tanpa memaksakan exact parity terhadap tampilan AppCompat existing.
- **REQ-VIS-013**: Struktur aksi pada workspace harus eksplisit dan konsisten
  antar-device portrait, sehingga aksi inti tidak bergantung pada overflow menu
  tersembunyi pada flow normal v1.
- **REQ-VIS-014**: Feedback pasca-simpan pada workspace harus memakai pola utama
  yang konsisten dan tetap terlihat tanpa menutupi canvas secara berkepanjangan.
- **REQ-VIS-015**: Save sheet harus mendefinisikan aturan dismiss secara
  eksplisit untuk state normal dan state `saving`.
- **CON-VIS-001**: Exact visual parity dengan aplikasi Kotlin tidak
  diwajibkan.
- **CON-VIS-002**: Visual redesign tidak boleh menambah langkah baru seperti
  onboarding, tab bar, wizard, atau bottom navigation pada flow inti v1.
- **CON-VIS-003**: Tidak boleh ada layout khusus landscape atau dependensi pada
  orientasi selain portrait.
- **CON-VIS-004**: Tablet v1 tidak boleh memakai dual-pane workspace atau split
  layout yang mengubah hierarki interaksi dasar.
- **CON-VIS-005**: `flutter_screenutil` tidak boleh dijadikan fondasi utama
  untuk breakpoint, pembagian kolom, atau penentuan struktur adaptive layout.
- **GUD-VIS-001**: Gunakan card, sheet, top app bar, dan tonal surface yang
  terasa modern tetapi tetap ringkas.
- **GUD-VIS-002**: Gunakan hierarchy typography yang jelas dengan maksimal satu
  judul dominan dan satu deskripsi ringkas per surface utama.
- **GUD-VIS-003**: Pastikan target sentuh penting setara minimal 48x48 logical
  pixels pada implementasi Flutter.
- **GUD-VIS-004**: Pada tablet, batasi lebar konten teks dan form agar tidak
  terlalu melebar dan tetap nyaman dipindai secara portrait.
- **GUD-VIS-005**: Pertahankan nuansa warna brand existing melalui role warna,
  tetapi final tint dapat dimodernisasi selama kontras dan hierarchy membaik.
- **GUD-VIS-006**: CTA utama pada main menu sebaiknya tetap terlihat pada first
  fold perangkat referensi smartphone portrait.

## 4. Interfaces & Data Contracts

### 4.1 Visual Direction Contract

| Area | Kontrak |
| --- | --- |
| Brand tone | Utilitarian, ringan, bersih, dan cepat dipahami |
| Continuity dari Kotlin | hero imagery, placeholder pensil, action card, warna brand hangat, top-level action yang jelas |
| Modernisasi utama | spacing lebih lega, hierarchy lebih rapi, card lebih bersih, sheet lebih sederhana, visual noise lebih rendah |
| Layout principle | single-flow vertical, canvas dominant, form singkat, tablet memakai centered constrained layout |
| Motion expectation | sederhana dan fungsional; tidak menjadi sumber ketergantungan usability |
| Implementation note | final widget dan tema diputuskan saat planning dan coding, bukan di dokumen ini |

### 4.2 Design Token Contract

#### Color Roles

| Role | Intent visual | Referensi baseline |
| --- | --- | --- |
| `primaryBrand` | identitas produk dan elemen utama | keluarga hijau dari `colorPrimary` existing |
| `accentWarm` | aksen sekunder, highlight ringan, atau emphasis tertentu | keluarga oranye-koral dari `orangesub1` dan `merahtombol` |
| `surfaceBase` | latar card, dialog, dan canvas frame | keluarga putih dan putih-abu |
| `textPrimary` | teks utama dan label penting | keluarga netral gelap seperti `warnateksjudul` |
| `textSecondary` | deskripsi, helper text, dan informasi sekunder | keluarga netral sedang seperti `warnatekssubjudul` |
| `outlineSubtle` | pemisah halus dan border ringan | keluarga abu garis existing |

#### Spacing, Radius, and Elevation Roles

| Token role | Nilai acuan | Catatan |
| --- | --- | --- |
| `spaceXs` | `8dp` | jarak sangat rapat |
| `spaceSm` | `12dp` | jarak komponen kecil |
| `spaceMd` | `16dp` | jarak standar surface |
| `spaceLg` | `24dp` | jarak antar section utama |
| `spaceXl` | `32dp` | jarak hero atau section besar |
| `radiusCard` | `12dp` sampai `16dp` | card dan container ringan |
| `radiusSheet` | `20dp` sampai `24dp` | bottom sheet atau dialog modern |
| `elevationSoft` | rendah | hindari shadow berat |

#### Typography Roles

| Role | Intent |
| --- | --- |
| `headlineSurface` | judul utama surface seperti main menu atau save sheet |
| `titleSection` | judul card atau section penting |
| `bodyPrimary` | isi utama dan helper text |
| `labelAction` | teks tombol atau aksi penting |
| `labelMeta` | informasi kecil seperti format hint |

### 4.3 Workspace Action Layout Contract

| Area | Kontrak |
| --- | --- |
| Smartphone portrait | gunakan `Top App Bar` dengan navigation affordance dan maksimal satu icon pendamping; aksi utama workspace ditempatkan pada action row tetap di bawah app bar |
| Tablet portrait | struktur sama dengan smartphone portrait; perubahan hanya pada lebar container, bukan pada hierarki aksi |
| Empty state | `Ganti Warna`, `Simpan`, dan `Clear` tetap terlihat; `Simpan` dan `Clear` nonaktif |
| Dirty state | `Ganti Warna`, `Simpan`, dan `Clear` terlihat jelas tanpa overflow |
| Consistency rule | implementasi tidak boleh memindahkan aksi inti flow normal ke overflow menu tersembunyi |

### 4.4 Responsive Container Contract

| Surface | Smartphone portrait | Tablet portrait |
| --- | --- | --- |
| Splash | komposisi vertikal penuh layar | komposisi tetap vertikal dengan konten terpusat |
| Main Menu | hero ringkas di atas, card action bertumpuk | hero dan card tetap satu alur vertikal dengan max width sekitar `720dp` |
| Signature Workspace | top app bar, action row tetap, helper ringkas, canvas dominan | struktur sama dengan lebar workspace terkontrol sekitar `840dp` |
| Save Sheet | bottom sheet atau modal sempit dengan form vertikal | sheet atau dialog terpusat dengan max width sekitar `560dp` |
| Help/About | sheet atau dialog ringkas dan dapat scroll | dialog atau sheet terpusat dengan max width sekitar `560dp` |
| Color Picker | grid warna sederhana mengikuti seluruh preset existing | grid warna tetap sederhana dengan spacing lebih lega tanpa mengurangi jumlah preset |

### 4.5 Wireframe Notation

Gunakan interpretasi berikut saat membaca wireframe Markdown:

- `[Primary]` untuk aksi utama
- `[Secondary]` untuk aksi sekunder
- `( )` untuk radio option yang belum dipilih
- `(*)` untuk radio option yang dipilih
- `[Card]` untuk container penting
- `[Canvas]` untuk area tanda tangan
- `[Sheet]` atau `[Dialog]` untuk surface overlay
- `...` untuk konten teks ringkas yang tidak perlu ditulis penuh
- `dis.` untuk affordance terlihat tetapi nonaktif

### 4.6 Surface Wireframes

#### SplashPage

```text
+--------------------------------------------------+
|                                                  |
|                  Logo aplikasi                   |
|              Tanda Tangan Digital                |
|         Buat tanda tangan dengan cepat           |
|                                                  |
|                loading indicator                 |
|                                                  |
+--------------------------------------------------+
```

Catatan:

- Splash harus sangat ringkas dan tidak memuat CTA tambahan.
- Tablet portrait mempertahankan komposisi yang sama dengan konten tetap
  terpusat.

#### MainMenuPage

```text
+--------------------------------------------------+
| Top App Bar                                      |
+--------------------------------------------------+
| [Hero Card / Hero Header]                        |
| Ilustrasi pena atau signature cue                |
| Tanda Tangan Digital                             |
| Buat tanda tangan dengan cepat dan ringan        |
+--------------------------------------------------+
| [Primary Action Card]                            |
| Buat Tanda Tangan                                |
| Mulai menggambar di workspace                    |
|                                      [Mulai]     |
+--------------------------------------------------+
| [Support Card]                                   |
| Bantuan                                          |
| Cara pakai singkat                               |
|                              [Lihat Bantuan]     |
|                              [Tentang Aplikasi]  |
+--------------------------------------------------+
```

Catatan:

- Hero boleh mereinterpretasi header kolaps Kotlin menjadi card hero yang lebih
  bersih.
- Tablet portrait tetap satu kolom dan tidak berubah menjadi grid dua panel.
- Action `Mulai` tetap paling dominan secara visual.
- CTA `Mulai` sebaiknya tetap terlihat pada first fold perangkat referensi
  smartphone portrait.

#### SignatureWorkspacePage - Empty State

```text
+--------------------------------------------------+
| [Back] Tanda Tangan                              |
+--------------------------------------------------+
| [Action Row] [Ganti Warna] [Save dis.] [Clear dis.] |
+--------------------------------------------------+
| Tulis tanda tangan Anda pada area di bawah       |
+--------------------------------------------------+
| [Canvas Card]                                    |
|                                                  |
|              placeholder pensil                  |
|        Belum ada tanda tangan pada canvas        |
|                                                  |
|                                                  |
+--------------------------------------------------+
```

Catatan:

- Placeholder pensil dipertahankan sebagai continuity cue penting.
- Save dan Clear terlihat konsisten tetapi nonaktif pada empty state.
- Gunakan action row tetap tepat di bawah app bar untuk mencegah overflow pada
  smartphone portrait dan menjaga konsistensi antar-device.
- Pada tablet portrait, canvas tetap dominan dan area bantu tidak boleh
  mengambil ruang lebih besar dari canvas.

#### SignatureWorkspacePage - Dirty State

```text
+--------------------------------------------------+
| [Back] Tanda Tangan                              |
+--------------------------------------------------+
| [Action Row] [Ganti Warna] [Save] [Clear]        |
+--------------------------------------------------+
| Tulis tanda tangan Anda pada area di bawah       |
+--------------------------------------------------+
| [Canvas Card]                                    |
|                                                  |
|      stroke pengguna terlihat pada canvas        |
|                                                  |
|                                                  |
+--------------------------------------------------+
| [Inline Status Region] success / error message   |
+--------------------------------------------------+
```

Catatan:

- Setelah dirty state tercapai, placeholder hilang total.
- Workspace tetap satu alur vertikal dan tidak menambah panel preview.
- Feedback pasca-simpan pada workspace v1 harus memakai satu pola utama yang
  konsisten berupa inline banner atau status region ringan di bawah canvas
  section atau tepat setelah action row.
- Snackbar boleh dipakai sebagai pelengkap sekunder, tetapi tidak menjadi
  satu-satunya sumber informasi sukses atau gagal pada flow simpan.
- Feedback tidak boleh menutupi affordance utama secara berkepanjangan.

#### ColorPickerSheet

```text
+----------------------------------------------+
| [Sheet] Pilih Warna                           |
| Warna baru berlaku untuk goresan berikutnya   |
|                                              |
| [o] [o] [o] [o] [o] [o]                      |
| [o] [o] [o] [o] [o] [o]                      |
| [o] [o] [o] [o] [o] [o]                      |
| [o] [o] [o] [o]                              |
|                                              |
|                            [Tutup]           |
+----------------------------------------------+
```

Catatan:

- Grid warna mengikuti baseline preset existing dan harus memuat seluruh `22`
  preset warna pada v1.
- Pilihan aktif harus jelas, tetapi perubahan warna hanya berlaku untuk stroke
  berikutnya.
- Urutan visual preset harus mengikuti source of truth existing agar parity
  jumlah dan urutan tetap terjaga.

#### SaveSignatureSheet

```text
+----------------------------------------------+
| [Sheet] Simpan Tanda Tangan                   |
| Simpan hasil ke perangkat Android Anda        |
|                                              |
| Nama file                                    |
| [__________________________]                  |
|                                              |
| Format                                       |
| (*) JPG  latar putih                         |
| ( ) PNG  latar transparan                    |
|                                              |
|                          [Batal] [Simpan]    |
+----------------------------------------------+
```

Catatan:

- Form hanya memuat nama file dan format.
- Pada tablet portrait, gunakan lebar terpusat dan jangan membuat form terlalu
  melebar.
- CTA `Simpan` menjadi aksi utama, sedangkan `Batal` tampil sekunder.
- Tombol `Batal`, back, dan dismiss eksplisit oleh pengguna boleh menutup
  save sheet hanya saat state belum `saving`.
- Saat state `saving`, swipe-down sheet, tap-outside, dan dismiss non-eksplisit
  harus dinonaktifkan sampai hasil simpan kembali ke `saveSuccess` atau
  `saveFailure`.

#### HelpSheet atau HelpDialog

```text
+----------------------------------------------+
| [Sheet] Bantuan                               |
| Cara memakai aplikasi                         |
|                                              |
| 1. Buka workspace                             |
| 2. Gambar tanda tangan                        |
| 3. Pilih warna jika perlu                     |
| 4. Simpan sebagai JPG atau PNG                |
|                                              |
|                                [Tutup]        |
+----------------------------------------------+
```

Catatan:

- Visual help harus sederhana dan informatif.
- Jika konten bertambah, surface boleh scroll secara vertikal.

#### AboutSheet atau AboutDialog

```text
+----------------------------------------------+
| [Sheet] Tentang Aplikasi                      |
| Nama aplikasi                                 |
| Versi aplikasi                                |
| Deskripsi singkat                             |
| Identitas pengembang bila tersedia            |
|                                              |
|                                [Tutup]        |
+----------------------------------------------+
```

Catatan:

- Tentang aplikasi harus terlihat sebagai informasi sekunder.
- Tidak boleh ada CTA yang memindahkan flow utama tanpa niat pengguna.

### 4.7 Visual State and Feedback Contract

| State | Kontrak visual |
| --- | --- |
| `empty` | placeholder terlihat, aksi save dan clear nonaktif, canvas tetap dominan |
| `dirty` | placeholder hilang, stroke terlihat jelas, save dan clear aktif |
| `saving` | CTA simpan nonaktif sementara, indikator progres ringan terlihat, dismiss save sheet non-eksplisit dinonaktifkan |
| `saveSuccess` | feedback singkat dan kontekstual, canvas tetap ada |
| `saveFailure` | feedback gagal jelas, canvas tetap ada, retry dimungkinkan |

## 5. Acceptance Criteria

- **AC-VIS-001**: Given planner atau developer membaca dokumen ini, When mereka
  menurunkan task UI, Then seluruh surface utama v1 memiliki acuan wireframe
  Markdown yang eksplisit.
- **AC-VIS-002**: Given wireframe main menu dan workspace ditinjau, When flow
  dibandingkan dengan PRD dan spec parity, Then tidak ada langkah baru yang
  memperpanjang flow inti secara tidak perlu.
- **AC-VIS-003**: Given wireframe workspace `empty` dan `dirty` ditinjau, When
  state dibandingkan, Then perbedaan visual antar-state terlihat jelas.
- **AC-VIS-004**: Given save surface ditinjau, When elemen form dihitung, Then
  elemen inti hanya terdiri dari nama file dan pilihan format.
- **AC-VIS-004A**: Given workspace wireframe ditinjau, When affordance aksi
  utama dievaluasi, Then tidak ada overflow aksi inti pada smartphone portrait
  karena struktur action row dan app bar sudah dipisahkan secara eksplisit.
- **AC-VIS-005**: Given wireframe tablet portrait ditinjau, When layout
  dievaluasi, Then konten dibatasi lebar dan tidak memakai dual-pane atau
  landscape-specific layout.
- **AC-VIS-006**: Given continuity cue baseline ditinjau, When wireframe
  dibandingkan dengan aplikasi Kotlin existing, Then placeholder pensil,
  konteks hero, dan affordance aksi utama tetap terwakili.
- **AC-VIS-006A**: Given color picker wireframe ditinjau, When dibandingkan
  dengan baseline existing, Then wireframe tetap mengakomodasi seluruh `22`
  preset warna existing tanpa mengubah rule parity jumlah dan urutan.
- **AC-VIS-007**: Given dokumen ini dibandingkan dengan spec lain, When
  diperiksa, Then tidak ada kontradiksi terhadap permission timing,
  post-save behavior, responsive constraint, `flutter_screenutil`, atau
  keputusan `portrait-only`.
- **AC-VIS-008**: Given implementasi memilih memakai `flutter_screenutil`, When
  keputusan visual diperiksa, Then penggunaan library itu tetap terbatas pada
  token UI dan tidak menggantikan contract responsive layout dokumen ini.
- **AC-VIS-009**: Given save sheet berada pada state `saving`, When pengguna
  mencoba dismiss non-eksplisit, Then surface tidak tertutup sampai proses
  selesai.

## 6. Test Automation Strategy

- **Test Levels**: Manual design review, widget verification, selective golden
  review bila disetujui tim pada fase planning
- **Frameworks**: `flutter_test` untuk widget verification dan golden tooling
  hanya bila benar-benar dipilih pada fase planning
- **Test Data Management**: Gunakan state tiruan `empty`, `dirty`, `saving`,
  `saveSuccess`, dan `saveFailure` untuk memvalidasi hierarchy visual utama
- **CI/CD Integration**: Tidak mewajibkan exact pixel parity; bila golden test
  dipakai, scope-nya hanya pada surface kunci yang disetujui tim
- **Coverage Requirements**: Surface utama dan state visual penting harus punya
  evidence review atau evidence otomatis sebelum QA hardening
- **State Verification Focus**: Verifikasi khusus diperlukan pada action row
  workspace, inline feedback region, color picker preset count, dan aturan
  dismiss save sheet
- **Performance Testing**: Layout harus tetap ringan, tidak overflow, dan tidak
  bergantung pada animasi berat untuk usable state

## 7. Rationale & Context

Saat ini repo belum memiliki mockup visual formal. Yang tersedia hanyalah PRD,
spec behavior, dan baseline layout aplikasi Kotlin existing. Karena pengguna
ingin visual v1 dimodernisasi namun tetap terdokumentasi rapi, wireframe
Markdown dipilih sebagai artefak spesifikasi yang paling cepat, presisi, dan
mudah direview lintas tim.

Dokumen ini sengaja tidak menetapkan exact visual parity. Sebaliknya, dokumen
ini menetapkan batas yang jelas antara:

- apa yang harus tetap sama secara perilaku
- apa yang boleh dimodernisasi secara visual
- continuity cue mana yang tetap dipertahankan agar produk terasa familiar

## 8. Dependencies & External Integrations

### External Systems

- **EXT-VIS-001**: Perangkat Android smartphone dan tablet portrait sebagai
  target rendering utama

### Third-Party Services

- **SVC-VIS-001**: Tidak ada service eksternal wajib untuk wireframe dan arah
  visual v1

### Infrastructure Dependencies

- **INF-VIS-001**: Responsive layout contract dari spec arsitektur
- **INF-VIS-002**: Storage dan permission flow dari spec infrastruktur untuk
  memastikan affordance save tidak misleading

### Data Dependencies

- **DAT-VIS-001**: Baseline resource visual existing seperti placeholder pensil,
  header imagery, warna brand, dan struktur surface Kotlin

### Technology Platform Dependencies

- **PLT-VIS-001**: Material 3 theme system Flutter
- **PLT-VIS-002**: Constraint-based responsive layout Flutter
- **PLT-VIS-003**: `flutter_screenutil` hanya sebagai helper token UI terbatas

### Compliance Dependencies

- **COM-VIS-001**: Dokumen ini tidak mengubah constraint legal atau produk
  terhadap hasil tanda tangan gambar

## 9. Examples & Edge Cases

```text
Edge case 1:
Tablet portrait berukuran lebar.
Hasil yang benar = konten utama tetap terpusat dan dibatasi lebar,
bukan melebar penuh atau berubah menjadi dua panel.

Edge case 2:
Workspace masih kosong.
Hasil yang benar = placeholder pensil terlihat jelas, save tetap nonaktif,
dan struktur action row tetap stabil.

Edge case 3:
Feedback save gagal muncul.
Hasil yang benar = pesan terlihat kontekstual, tetapi canvas dan affordance
utama tetap tersedia.

Edge case 4:
Pengguna menutup save sheet saat proses simpan masih berjalan.
Hasil yang benar = dismiss non-eksplisit ditahan sampai proses selesai.
```

## 10. Validation Criteria

- Semua surface utama pada flow v1 memiliki wireframe Markdown acuan
- Tidak ada konflik antara dokumen ini dengan PRD atau spec behavior existing
- Batas antara parity perilaku dan modernisasi visual tertulis eksplisit
- Continuity cue dari baseline Kotlin cukup jelas untuk dijadikan pegangan
- Planner dapat menurunkan task UI smartphone dan tablet portrait tanpa asumsi
  visual baru yang tidak terdokumentasi
- Struktur aksi workspace, pola feedback save, dan dismiss save sheet cukup
  eksplisit untuk diturunkan menjadi task implementasi dan QA

## 11. Related Specifications / Further Reading

- [Spec Design Feature Parity and User Flows](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec Design Signature Canvas and Export](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-signature-canvas-and-export.md)
- [Spec Architecture Flutter Android Target](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/architecture/spec-architecture-flutter-android-target.md)
- [Spec Infrastructure Android Storage, Media, and Permissions](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md)
- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)


## 12. Planning Normalization Note

Catatan normalisasi untuk current planning cycle:

- `minSdk` mengikuti `flutter.minSdkVersion`.
- `targetSdk` mengikuti `flutter.targetSdkVersion`.
- Karena target SDK mengikuti default Flutter, implementasi UI wajib
  memasukkan validasi `safe area`, `system insets`, dan perilaku
  `edge-to-edge` pada smartphone maupun tablet portrait.
- Telemetry tidak masuk current planning cycle dan tidak memengaruhi task UI v1.
