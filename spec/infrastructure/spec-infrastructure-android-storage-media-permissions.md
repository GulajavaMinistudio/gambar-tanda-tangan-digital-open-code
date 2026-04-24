---
title: Android Storage, Media, and Permission Infrastructure Contract
version: 1.1-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - infrastructure
  - android
  - storage
  - mediastore
  - permissions
---

# Introduction

Dokumen ini menetapkan kontrak teknis untuk penyimpanan hasil gambar, interaksi
dengan koleksi gambar publik perangkat, dan penanganan permission Android yang
relevan untuk flow simpan pada aplikasi Flutter Android.

## 1. Purpose & Scope

Tujuan dokumen ini adalah menghilangkan ambiguitas teknis pada area yang paling
berisiko saat migrasi, yaitu save flow Android modern.

Scope dokumen ini mencakup:

- strategi storage per rentang API
- kontrak MediaStore
- timing permission
- error taxonomy dan mapping UX
- interface infrastruktur yang harus ada
- implikasi default SDK Flutter terhadap rentang API yang harus diuji

Dokumen ini tidak membahas detail UI sheet, wording final pesan, atau release
rollout.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Legacy storage | Pola akses shared storage yang masih memerlukan permission storage lawas |
| Scoped storage | Model Android modern yang membatasi akses storage luas |
| Own media creation | Pembuatan file media baru oleh aplikasi ke koleksi publik perangkat |
| Broad storage permission | Permission baca atau tulis storage luas yang tidak spesifik pada operasi create own media modern |
| Media visibility | Kondisi saat hasil simpan sudah dapat ditemukan dari gallery atau aplikasi kompatibel |

## 3. Requirements, Constraints & Guidelines

- **REQ-INF-001**: Satu aksi simpan harus menghasilkan satu file logis.
- **REQ-INF-002**: File hasil final harus disimpan ke koleksi gambar publik
  perangkat pada folder relatif `Pictures/TTD_Digital`.
- **REQ-INF-003**: Permission hanya boleh diminta saat user mengeksekusi save
  dan OS memang membutuhkannya.
- **REQ-INF-004**: Untuk API `21-28`, save ke shared public pictures path boleh
  meminta permission storage legacy saat belum granted.
- **REQ-INF-005**: Untuk API `29-32`, save harus menggunakan `MediaStore` dan
  tidak meminta broad storage permission hanya untuk create own media.
- **REQ-INF-006**: Untuk API `33+`, save harus menggunakan `MediaStore` dan
  tidak meminta `READ_MEDIA_IMAGES` hanya untuk create own media.
- **REQ-INF-007**: Hasil sukses minimal harus mengembalikan nama file final dan
  identifier hasil yang dapat direferensikan UI.
- **REQ-INF-008**: Kegagalan simpan tidak boleh menghapus isi canvas.
- **REQ-INF-009**: UI tidak boleh menangani branching API level secara langsung.
- **REQ-INF-010**: Aplikasi tidak boleh menghasilkan file `original` dan
  `compressed` terpisah dari satu aksi simpan.
- **CON-INF-001**: Save flow tidak boleh bergantung pada private app directory
  sebagai lokasi akhir hasil final.
- **CON-INF-002**: Permission tidak boleh diminta pada startup, main menu, atau
  saat workspace baru dibuka.
- **CON-INF-003**: Error platform harus diterjemahkan ke taxonomy error
  terstruktur sebelum mencapai UI.
- **CON-INF-004**: `minSdk` dan `targetSdk` mengikuti default Flutter framework,
  yaitu `flutter.minSdkVersion` dan `flutter.targetSdkVersion`.
- **GUD-INF-001**: Gunakan mekanisme penulisan aman agar file setengah jadi
  tidak terekspos ke gallery.
- **GUD-INF-002**: Sediakan verifier atau pengecekan visibilitas hasil untuk
  acceptance testing.

## 4. Interfaces & Data Contracts

### 4.1 API Range Strategy

| API range | Strategi target | Permission runtime untuk save | Status |
| --- | --- | --- | --- |
| `21-28` | shared public pictures path + media registration | permission storage legacy bila belum granted | Conditional by API |
| `29-32` | `MediaStore` dengan `RELATIVE_PATH` | tidak meminta broad storage permission untuk create own media | Final |
| `33+` | `MediaStore` dengan create own media flow | tidak meminta `READ_MEDIA_IMAGES` hanya untuk create own media | Final |

### 4.2 Required Interfaces

| Interface | Kontrak |
| --- | --- |
| `PermissionGateway` | memeriksa status, meminta permission, membedakan denial biasa dan permanen |
| `MediaStorageGateway` | menulis file final, mendaftarkan media, dan mengembalikan hasil terstruktur |
| `MediaVisibilityVerifier` | memverifikasi visibilitas hasil dalam batas acceptance |

### 4.3 Storage Response Contract

| Field | Keterangan |
| --- | --- |
| `finalFileName` | nama file akhir setelah sanitization dan collision handling |
| `outputFormat` | `jpg` atau `png` |
| `resultUri` | identifier hasil yang aman untuk direferensikan |
| `failureReason` | kategori gagal bila operasi tidak sukses |

### 4.4 Error Taxonomy

| Error | Kontrak UI |
| --- | --- |
| `permissionDenied` | tampilkan pesan bahwa izin diperlukan untuk menyimpan hasil |
| `permissionPermanentlyDenied` | tampilkan arahan menuju settings aplikasi |
| `storageUnavailable` | tampilkan pesan storage tidak tersedia |
| `mediaInsertFailed` | tampilkan pesan gagal menyimpan ke gallery |
| `mediaWriteFailed` | tampilkan pesan gagal menulis file |
| `mediaIndexingTimeout` | tampilkan pesan simpan berhasil tetapi visibilitas gallery mungkin tertunda |
| `unknownFailure` | tampilkan pesan gagal umum yang tetap kontekstual |

## 5. Acceptance Criteria

- **AC-INF-001**: Given perangkat API `21-28`, When user menekan simpan,
  Then permission storage legacy hanya diminta bila belum granted dan tidak
  diminta sebelum aksi simpan.
- **AC-INF-002**: Given perangkat API `29-32`, When user menekan simpan,
  Then aplikasi menyimpan lewat `MediaStore` tanpa broad storage permission
  untuk create own media.
- **AC-INF-003**: Given perangkat API `33+`, When user menekan simpan, Then
  aplikasi tidak meminta `READ_MEDIA_IMAGES` hanya untuk create own media.
- **AC-INF-004**: Given save sukses, When hasil dikembalikan ke application
  layer, Then nama file final dan identifier hasil tersedia.
- **AC-INF-005**: Given satu aksi simpan dijalankan, When save sukses, Then
  hanya satu file logis yang dihasilkan.
- **AC-INF-006**: Given permission ditolak, When save dihentikan, Then canvas
  tetap ada dan user menerima feedback kontekstual.
- **AC-INF-007**: Given save sukses, When acceptance diuji, Then hasil dapat
  ditemukan pada `Pictures/TTD_Digital` dalam batas waktu yang disepakati.

## 6. Validation Criteria

- Timing permission konsisten dengan spec parity dan README paket
- Tidak ada wording yang mengizinkan file ganda per satu save
- API range strategy dapat diturunkan ke matriks uji tanpa interpretasi ulang
- Rentang API sudah konsisten dengan default Flutter SDK values
- Error taxonomy cukup rinci untuk dipetakan ke UX dan QA

## 7. Related Specifications / Further Reading

- [Spec Architecture Flutter Android Target](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/architecture/spec-architecture-flutter-android-target.md)
- [Spec Design Feature Parity and User Flows](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec Design Signature Canvas and Export](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-signature-canvas-and-export.md)
- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
