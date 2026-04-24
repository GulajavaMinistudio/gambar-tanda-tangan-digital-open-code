---
title: Signature Canvas and Export Design Contract
version: 1.0-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - design
  - canvas
  - export
  - jpg
  - png
---

# Introduction

Dokumen ini menetapkan kontrak perilaku dan aturan domain untuk canvas tanda
tangan, warna preset, clear action, filename, dan export gambar agar hasil
implementasi konsisten dengan PRD serta parity behavior yang sudah diputuskan.

## 1. Purpose & Scope

Scope dokumen ini mencakup:

- perilaku canvas
- placeholder dan dirty state
- warna preset
- clear action
- save form
- filename normalization
- export `JPG` dan `PNG`
- post-save behavior

Dokumen ini tidak membahas detail teknis Android permission branch atau release
cutover.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Stroke | Goresan yang dihasilkan dari sentuhan pengguna pada canvas |
| Dirty state | State saat canvas sudah memiliki minimal satu stroke |
| Placeholder | Visual penanda state kosong pada workspace |
| Collision | Kondisi saat nama file final sudah ada di lokasi target |
| Sanitization | Proses normalisasi nama file agar aman untuk sistem file |
| Export format | Format akhir gambar yang dipilih pengguna, yaitu `JPG` atau `PNG` |

## 3. Requirements, Constraints & Guidelines

- **REQ-CAN-001**: Canvas harus selalu tersedia pada workspace.
- **REQ-CAN-002**: Placeholder hanya boleh terlihat saat canvas belum memiliki
  stroke.
- **REQ-CAN-003**: Aksi simpan dan clear harus nonaktif pada `empty state`.
- **REQ-CAN-004**: Aksi clear harus menghapus seluruh canvas dalam satu langkah.
- **REQ-CAN-005**: v1 tidak menyediakan undo atau redo.
- **REQ-CAN-006**: `JPG` harus selalu diekspor dengan latar putih solid.
- **REQ-CAN-007**: `PNG` harus selalu diekspor dengan latar transparan.
- **REQ-CAN-008**: Nama file harus di-trim dari whitespace kiri dan kanan.
- **REQ-CAN-009**: Karakter terlarang harus dinormalisasi menjadi `_`.
- **REQ-CAN-010**: Jika normalisasi menghasilkan nama kosong, save harus gagal
  dengan validasi.
- **REQ-CAN-011**: Saat collision terjadi, aplikasi harus menambahkan suffix
  `_yyyyMMdd_HHmmss` pada basis nama file.
- **REQ-CAN-012**: Save sukses tidak boleh mereset canvas otomatis.
- **REQ-CAN-013**: Save gagal tidak boleh menghapus isi canvas.
- **REQ-CAN-014**: Jumlah dan urutan warna preset pada v1 harus mengikuti
  baseline existing.
- **CON-CAN-001**: Warna baru hanya boleh berlaku untuk stroke berikutnya dan
  tidak mengubah stroke yang sudah ada.
- **CON-CAN-002**: Export tidak boleh menambahkan margin buatan yang tidak
  berasal dari ukuran canvas.
- **CON-CAN-003**: Rebuild UI tidak boleh menghapus stroke yang sudah ada
  tanpa aksi eksplisit pengguna.
- **GUD-CAN-001**: Resolusi export sebaiknya setara dengan ukuran render efektif
  canvas dikalikan device pixel ratio aktif.
- **GUD-CAN-002**: Feedback save sukses sebaiknya menyebut nama file final atau
  format hasil.

## 4. Interfaces & Data Contracts

### 4.1 Canvas Contract

| Area | Kontrak |
| --- | --- |
| Input | Pengguna menggambar dengan sentuhan jari |
| Respons | Goresan harus terasa halus dan natural untuk pemakaian normal |
| Placeholder | Terlihat pada state kosong, hilang pada dirty state |
| Save availability | Aktif hanya setelah minimal satu stroke ada |
| Clear availability | Aktif hanya setelah minimal satu stroke ada |
| Orientation | Portrait-only pada v1 |

### 4.2 Color Contract

| Area | Kontrak |
| --- | --- |
| Source of truth | Mengikuti baseline existing `Konstans.INT_KODE_WARNA` |
| Selection mode | Satu warna preset pada satu waktu |
| Effect | Hanya untuk stroke berikutnya |
| Custom color picker | Out of scope untuk v1 |

### 4.3 Save Form Contract

| Elemen | Aturan |
| --- | --- |
| Nama file | wajib diisi, tidak boleh hanya whitespace |
| Format default | `JPG` |
| Format pilihan | `JPG`, `PNG` |
| Extension | dikelola aplikasi berdasarkan format |
| Submit | tidak memproses input kosong |

### 4.4 File Name Contract

Karakter terlarang yang wajib dinormalisasi:

- `\`
- `/`
- `:`
- `*`
- `?`
- `"`
- `<`
- `>`
- `|`

Contoh:

```text
Input pengguna: TandaTangan Saya
Output normal: TandaTangan Saya.jpg
Output saat collision: TandaTangan Saya_20260327_093015.jpg
```

### 4.5 Export Contract

| Area | `JPG` | `PNG` |
| --- | --- | --- |
| Background | Putih solid | Transparan |
| MIME type | `image/jpeg` | `image/png` |
| Extension | `.jpg` | `.png` |
| Alpha channel | Tidak dipertahankan | Dipertahankan |

## 5. Acceptance Criteria

- **AC-CAN-001**: Given workspace kosong, When halaman ditampilkan, Then
  placeholder terlihat dan aksi simpan serta clear nonaktif.
- **AC-CAN-002**: Given user membuat goresan pertama, When dirty state tercapai,
  Then placeholder hilang dan aksi simpan serta clear aktif.
- **AC-CAN-003**: Given user mengganti warna aktif, When user menggambar stroke
  berikutnya, Then warna baru hanya diterapkan pada stroke baru.
- **AC-CAN-004**: Given user memilih clear, When aksi selesai, Then seluruh
  canvas dibersihkan dan state kembali menjadi `empty`.
- **AC-CAN-005**: Given nama file kosong atau hanya whitespace, When user
  men-submit save form, Then save ditolak dan validasi muncul.
- **AC-CAN-006**: Given format `JPG` dipilih, When save sukses, Then hasil
  akhir memiliki latar putih.
- **AC-CAN-007**: Given format `PNG` dipilih, When save sukses, Then hasil
  akhir mempertahankan transparansi.
- **AC-CAN-008**: Given collision nama file terjadi, When file final dibuat,
  Then suffix `_yyyyMMdd_HHmmss` ditambahkan pada basis nama file.
- **AC-CAN-009**: Given save sukses, When feedback ditampilkan, Then canvas
  tetap tersedia dan tidak auto-reset.
- **AC-CAN-010**: Given save gagal, When feedback gagal muncul, Then isi canvas
  tetap dipertahankan.

## 6. Test Automation Strategy

- **Test Levels**: Unit, widget, integration
- **Frameworks**: `flutter_test` dan automation integration test sesuai fase
  planning
- **Test Data Management**: Gunakan data nama file tiruan, collision tiruan,
  dan mock canvas state untuk menguji rule domain
- **CI/CD Integration**: Rule filename, export format, dan post-save behavior
  wajib diturunkan menjadi test otomatis
- **Coverage Requirements**: Semua aturan pada `REQ-CAN-006` sampai
  `REQ-CAN-013` harus memiliki pembuktian otomatis atau test harness yang
  disetujui
- **Performance Testing**: Capture dan export diverifikasi terhadap target save
  duration pada device referensi

## 7. Rationale & Context

Canvas dan export adalah inti value proposition produk. Karena itu, dokumen ini
menetapkan rule yang sangat eksplisit, terutama pada area yang mudah berubah
saat migrasi lintas framework: placeholder, enablement tombol, warna preset,
filename, dan perilaku setelah save.

Keputusan untuk tidak membawa auto-reset dari aplikasi existing diambil agar
lebih selaras dengan PRD yang menolak hilangnya hasil pengguna secara
tiba-tiba.

## 8. Dependencies & External Integrations

### External Systems

- **EXT-CAN-001**: Layar sentuh perangkat Android - sumber input stroke

### Third-Party Services

- **SVC-CAN-001**: Tidak ada third-party service wajib untuk kontrak canvas

### Infrastructure Dependencies

- **INF-CAN-001**: Gateway storage dan permission dibutuhkan untuk menuntaskan
  save flow
- **INF-CAN-002**: Time provider dibutuhkan untuk suffix collision

### Data Dependencies

- **DAT-CAN-001**: Daftar warna preset existing dari baseline aplikasi

### Technology Platform Dependencies

- **PLT-CAN-001**: Mekanisme capture widget atau canvas Flutter yang mampu
  menghasilkan bytes gambar

### Compliance Dependencies

- **COM-CAN-001**: Hasil gambar tidak boleh diinterpretasikan sebagai legal
  e-signature artifact

## 9. Examples & Edge Cases

```text
Edge case 1:
Input nama file = "   "
Hasil = validasi gagal, save tidak dijalankan

Edge case 2:
Input nama file = "Tanda:Tangan?"
Hasil nama final = "Tanda_Tangan_.jpg" atau ".png"

Edge case 3:
Save gagal setelah user menggambar panjang
Hasil = canvas tetap ada, user dapat retry
```

## 10. Validation Criteria

- Aturan canvas konsisten dengan spec parity dan spec infrastruktur
- Tidak ada conflict wording tentang post-save behavior
- Jumlah dan urutan preset dinyatakan eksplisit sebagai parity baseline
- Filename rule cukup rinci untuk diturunkan menjadi unit test

## 11. Related Specifications / Further Reading

- [Spec Design Feature Parity and User Flows](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec Infrastructure Android Storage, Media, and Permissions](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md)
- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
