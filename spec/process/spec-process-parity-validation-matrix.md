---
title: Parity Validation Matrix and Sign-off Process
version: 1.3-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - process
  - parity
  - validation
  - qa-input
  - planning-input
  - bloc
  - cubit
  - responsive
  - edge-to-edge
---

# Introduction

Dokumen ini menetapkan cara tim membuktikan bahwa implementasi Flutter Android
memenuhi parity perilaku yang diwajibkan PRD dan cukup siap untuk masuk ke fase
QA hardening, UAT, dan release readiness.

## 1. Purpose & Scope

Dokumen ini menjadi jembatan antara PRD, paket spec, plan, dan QA. Scope-nya
mencakup:

- traceability user story ke spec dan evidence
- gate sign-off utama
- device and API validation matrix
- aturan severity defect sebelum sign-off
- penanganan item deferred seperti telemetry
- kebutuhan evidence untuk state management berbasis `BLoC Cubit`
- kebutuhan evidence responsive behavior pada smartphone dan tablet
- kebutuhan evidence `safe area`, `system insets`, dan `edge-to-edge`

Dokumen ini tidak menggantikan test plan detail. Dokumen ini menetapkan kerangka
validasi yang wajib dijaga oleh plan dan QA.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Evidence | Bukti yang cukup untuk menunjukkan perilaku sesuai requirement |
| Sign-off gate | Titik keputusan yang harus lolos sebelum lanjut ke fase berikutnya |
| Conditional requirement | Requirement yang hanya berlaku jika scope opsional diaktifkan |
| Deferred item | Requirement atau dokumen yang sengaja ditunda dan tidak masuk current planning cycle |
| Reference device | Perangkat atau environment yang dipakai sebagai baseline validasi |
| Major defect | Defect yang merusak kualitas flow inti walau tidak selalu crash |
| Cubit state test | Pengujian otomatis untuk memverifikasi urutan state yang dipancarkan oleh `Cubit` |

## 3. Requirements, Constraints & Guidelines

- **REQ-VAL-001**: Setiap user story PRD harus memiliki pemetaan ke minimal satu
  dokumen spec dan satu bentuk evidence.
- **REQ-VAL-002**: Seluruh requirement `P0` harus tervalidasi sebelum sign-off
  release readiness.
- **REQ-VAL-003**: Behavior gate harus memverifikasi alur, hasil akhir file,
  dan failure handling, bukan hanya tampilan.
- **REQ-VAL-004**: `TTD-014` harus diperlakukan sebagai item `Deferred`; story
  ini tidak masuk current planning cycle dan tidak menjadi gate planning atau
  release v1 saat ini.
- **REQ-VAL-005**: Perubahan perilaku yang disengaja dari baseline existing
  harus didokumentasikan dan disetujui sebelum implementation planning final.
- **REQ-VAL-006**: Device matrix harus mencakup minimal satu environment untuk
  cabang `21-28`, `29-32`, dan `33+`.
- **REQ-VAL-007**: Fitur yang mengelola state utama pengguna melalui `Cubit`
  harus memiliki evidence pengujian state yang eksplisit.
- **REQ-VAL-008**: Surface utama harus memiliki evidence responsive validation
  pada smartphone dan tablet Android.
- **REQ-VAL-009**: Surface utama harus memiliki evidence validasi `safe area`,
  `system insets`, dan perilaku `edge-to-edge`.
- **CON-VAL-001**: Requirement `P0` tidak boleh dinyatakan selesai hanya
  berdasarkan demo manual tanpa evidence yang relevan.
- **CON-VAL-002**: Defect blocker atau major pada flow inti menahan sign-off.
- **CON-VAL-003**: Telemetry tidak boleh dianggap blocker karena memang ditunda
  dari current planning cycle.
- **GUD-VAL-001**: Evidence boleh berupa unit test, `bloc_test` untuk `Cubit`,
  widget test, integration test, rekaman demo, screenshot terverifikasi, atau
  hasil manual UAT yang disetujui.
- **GUD-VAL-002**: Gunakan istilah `Final`, `Conditional`, dan `Deferred`
  secara konsisten dalam seluruh artefak validasi.

## 4. Interfaces & Data Contracts

### 4.1 Traceability Record Contract

| Field | Keterangan |
| --- | --- |
| `userStoryId` | ID user story PRD, misalnya `TTD-001` |
| `priority` | `P0`, `P1`, atau `P2` |
| `specRefs` | daftar spec utama yang menjadi sumber kebenaran |
| `evidenceType` | jenis evidence yang diterima |
| `status` | `Pending`, `Passed`, `Failed`, `Conditional`, atau `Deferred` |
| `notes` | catatan keputusan, deviasi, atau sign-off |

### 4.2 Traceability Matrix

| User story | Priority | Spec utama | Evidence minimal | Status validasi |
| --- | --- | --- | --- | --- |
| `TTD-001` | `P0` | Architecture, Feature Parity | startup demo atau integration proof | Final gate |
| `TTD-002` | `P0` | Architecture, Feature Parity | navigasi ke workspace | Final gate |
| `TTD-003` | `P0` | Feature Parity, Canvas and Export | bukti placeholder, dirty state, state emission utama, layout workspace usable, dan inset aman | Final gate |
| `TTD-004` | `P1` | Feature Parity, Canvas and Export | bukti warna baru hanya untuk stroke berikutnya | Final gate |
| `TTD-005` | `P0` | Feature Parity, Canvas and Export | bukti clear mengembalikan state kosong | Final gate |
| `TTD-006` | `P0` | Feature Parity, Canvas and Export | bukti validasi nama file, default `JPG`, dan form usable pada device target | Final gate |
| `TTD-007` | `P0` | Canvas and Export, Infrastructure | bukti `JPG` putih dan visible di gallery | Final gate |
| `TTD-008` | `P0` | Canvas and Export, Infrastructure | bukti `PNG` transparan dan visible di gallery | Final gate |
| `TTD-009` | `P0` | Feature Parity, Infrastructure | bukti permission granted, denied, permanently denied | Final gate |
| `TTD-010` | `P0` | Canvas and Export, Infrastructure | bukti feedback sukses dan nama file final | Final gate |
| `TTD-011` | `P0` | Canvas and Export, Infrastructure | bukti canvas tetap ada saat save gagal | Final gate |
| `TTD-012` | `P2` | Feature Parity | bukti help dapat diakses dari main menu | Final gate |
| `TTD-013` | `P2` | Feature Parity | bukti about dapat diakses dari main menu | Final gate |
| `TTD-014` | `P2` | Future Phase Telemetry | tidak menjadi evidence wajib pada current planning cycle | Deferred |

### 4.3 Sign-off Gates

| Gate | Kriteria inti |
| --- | --- |
| Scope gate | seluruh `P0` tersedia dan tervalidasi |
| Behavior gate | flow inti setara atau lebih baik dari baseline existing |
| Storage gate | hasil simpan muncul di koleksi gambar publik perangkat |
| Error gate | save gagal tidak menghapus canvas dan feedback jelas |
| State gate | `Cubit` utama pada flow inti memiliki evidence state transition yang memadai |
| Responsive gate | surface utama usable dan proporsional pada smartphone dan tablet dalam orientasi portrait |
| Inset gate | surface utama aman terhadap `safe area`, `system insets`, dan `edge-to-edge` |
| Performance gate | startup, save duration, dan gallery visibility sesuai target PRD |
| Documentation gate | plan dan QA plan dapat menaut langsung ke spec |

## 5. Acceptance Criteria

- **AC-VAL-001**: Given satu user story PRD dibaca, When tim membuka matriks
  validasi, Then tersedia referensi spec dan evidence minimal untuk story itu.
- **AC-VAL-002**: Given `TTD-014` ditunda dari current planning cycle, When
  sign-off dilakukan, Then telemetry tidak dianggap blocker untuk planning final
  maupun release readiness v1 saat ini.
- **AC-VAL-003**: Given defect blocker ditemukan pada flow inti, When sign-off
  dievaluasi, Then release readiness ditahan.
- **AC-VAL-004**: Given requirement `P0` belum punya evidence yang cukup, When
  status proyek ditinjau, Then requirement itu belum boleh dianggap selesai.
- **AC-VAL-005**: Given perubahan dari baseline existing disengaja, When hasil
  divalidasi, Then deviasi tersebut tercatat dan mendapat sign-off.
- **AC-VAL-006**: Given fitur workspace memakai `Cubit`, When evidence ditinjau,
  Then tersedia pembuktian state emission untuk skenario inti dan skenario gagal.
- **AC-VAL-007**: Given smartphone dan tablet diuji dalam orientasi portrait,
  When surface utama dirender, Then tidak ada overflow kritis, lebar konten
  tetap wajar, dan aplikasi tidak menyediakan landscape layout pada v1.
- **AC-VAL-008**: Given aplikasi menargetkan default target SDK Flutter, When
  surface utama diuji, Then konten penting tetap aman terhadap `safe area`,
  `system insets`, dan perilaku `edge-to-edge`.

## 6. Examples & Edge Cases

```text
Edge case 1:
Telemetry ditunda dari current planning cycle
Hasil yang benar = TTD-014 tercatat sebagai Deferred dan tidak menahan sign-off

Edge case 2:
UI terlihat benar, tetapi PNG ternyata tidak transparan
Hasil yang benar = behavior gate gagal walau visual terlihat baik

Edge case 3:
Permission flow lolos di API 33 tetapi gagal di API 27
Hasil yang benar = sign-off ditahan karena matrix API belum lengkap

Edge case 4:
Widget workspace tampil benar, tetapi Cubit tidak memancarkan state failure saat save gagal
Hasil yang benar = state gate belum lolos

Edge case 5:
Layout terlihat rapi, tetapi konten utama tertabrak system bars pada edge-to-edge
Hasil yang benar = inset gate belum lolos
```

## 7. Validation Criteria

- Seluruh user story memiliki record traceability
- Tidak ada ambiguity antara item Final, Conditional, dan Deferred
- Gate `P0` dapat dibaca tanpa interpretasi ulang
- Planner dan QA dapat menurunkan artefak kerja langsung dari matrix ini
- Kebutuhan pengujian state `Cubit` terlihat eksplisit untuk fitur inti
- Kebutuhan validasi smartphone, tablet, dan inset handling terlihat eksplisit

## 8. Related Specifications / Further Reading

- [Spec Architecture Flutter Android Target](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/architecture/spec-architecture-flutter-android-target.md)
- [Spec Design Feature Parity and User Flows](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-feature-parity-and-user-flows.md)
- [Spec Design Signature Canvas and Export](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/design/spec-design-signature-canvas-and-export.md)
- [Spec Infrastructure Android Storage, Media, and Permissions](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md)
- [Spec Schema Telemetry Events](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/schema/spec-schema-telemetry-events.md)
