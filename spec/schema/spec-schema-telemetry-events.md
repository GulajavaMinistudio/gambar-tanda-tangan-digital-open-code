---
title: Deferred Telemetry Event Schema for Future Phase
version: 1.1-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - schema
  - telemetry
  - analytics
  - deferred-scope
---

# Introduction

Dokumen ini mempertahankan referensi kontrak telemetry untuk future phase
setelah flow inti v1 stabil. Dokumen ini berstatus `Deferred` dan tidak menjadi
input current planning cycle.

## 1. Purpose & Scope

Dokumen ini dipertahankan agar tim tidak kehilangan arah ketika telemetry
nantinya dibuka kembali. Scope future-phase yang dicakup dokumen ini adalah:

- feature flag telemetry
- event catalog minimal
- parameter yang diizinkan
- data yang dilarang dikirim
- acceptance untuk mode aktif dan nonaktif

Dokumen ini tidak menjadi blocker untuk planning final maupun release readiness
v1 saat ini.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Telemetry | Event non-fungsional untuk observability minimal aplikasi |
| Feature flag | Pengendali konfigurasi untuk mengaktifkan atau mematikan telemetry |
| Sensitive data | Data yang tidak boleh dikirim karena tidak dibutuhkan oleh telemetry |
| Deferred spec | Spesifikasi yang sengaja ditunda dan tidak masuk current planning cycle |

## 3. Requirements, Constraints & Guidelines

- **REQ-TEL-001**: Telemetry ditunda dari current planning cycle dan hanya
  dibahas kembali pada future phase.
- **REQ-TEL-002**: Bila future phase telemetry dibuka, flow utama tetap harus
  berfungsi tanpa perubahan perilaku saat feature flag `false`.
- **REQ-TEL-003**: Event minimal future phase yang direncanakan tetap
  `app_open` dan `save_signature`.
- **REQ-TEL-004**: `save_signature` hanya boleh mengirim data hasil yang aman,
  bukan isi canvas atau path lokal file.
- **REQ-TEL-005**: Nama file mentah pengguna tidak boleh dikirim.
- **CON-TEL-001**: Telemetry tidak boleh memblokir flow startup maupun save.
- **CON-TEL-002**: Telemetry tidak boleh menjadi blocker sign-off bila fitur
  memang masih deferred.
- **GUD-TEL-001**: Bila future phase telemetry dibuka, default awal yang
  direkomendasikan tetap `telemetry_enabled = false` sampai product owner
  memberi keputusan baru.

## 4. Interfaces & Data Contracts

### 4.1 Feature Flag Contract

| Field | Nilai |
| --- | --- |
| Nama konseptual | `telemetry_enabled` |
| Default direkomendasikan untuk future phase | `false` |
| Dampak saat `false` | tidak ada event dikirim dan flow utama tetap sama |
| Status | Deferred future-phase reference |

### 4.2 Event Catalog

| Event | Trigger | Parameter minimum |
| --- | --- | --- |
| `app_open` | App berhasil masuk ke flow awal aplikasi | `app_version`, `android_api_level` |
| `save_signature` | Proses simpan selesai, sukses atau gagal | `result`, `output_format`, `android_api_level` |

### 4.3 Forbidden Data

- isi canvas
- bitmap hasil
- URI hasil
- nama file mentah pengguna
- path lokal file
- data pribadi lain yang tidak dibutuhkan observability

## 5. Validation Criteria

- Dokumen ini jelas ditandai sebagai deferred future-phase reference
- Tidak ada conflict dengan parity validation matrix
- Payload yang diizinkan dan dilarang dibedakan eksplisit
- Dokumen ini tidak dibaca sebagai input wajib current planning cycle

## 6. Related Specifications / Further Reading

- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
- [Spec Architecture Flutter Android Target](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/architecture/spec-architecture-flutter-android-target.md)
