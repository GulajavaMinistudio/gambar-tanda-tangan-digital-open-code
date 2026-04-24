---
title: Release Cutover Process from Kotlin to Flutter Android
version: 1.0-draft
date_created: 2026-03-27
last_updated: 2026-03-27
owner: Specification Architect
tags:
  - process
  - release
  - cutover
  - optional-scope
---

# Introduction

Dokumen ini memberi kerangka transisi rilis dari aplikasi Kotlin existing ke
Flutter Android setelah parity perilaku dinyatakan cukup oleh tim. Dokumen ini
bersifat opsional pada fase spec awal, tetapi penting jika tim ingin
memformalkan cutover dan rollback.

## 1. Purpose & Scope

Scope dokumen ini mencakup:

- entry criteria cutover
- tahapan sign-off menuju release
- kriteria maintenance-only untuk app Kotlin
- rollback trigger

Dokumen ini tidak menggantikan release checklist detail maupun runbook operasional.

## 2. Definitions

| Istilah | Definisi |
| --- | --- |
| Cutover | Peralihan resmi basis aplikasi dari Kotlin existing ke Flutter Android |
| Maintenance-only | Mode saat aplikasi Kotlin tidak lagi menerima pengembangan fitur baru |
| Rollback trigger | Kondisi yang mewajibkan peninjauan ulang atau penundaan release |

## 3. Requirements, Constraints & Guidelines

- **REQ-RLS-001**: Cutover tidak boleh dilakukan sebelum seluruh requirement
  `P0` tervalidasi.
- **REQ-RLS-002**: Tidak boleh ada defect blocker atau major terbuka pada flow
  inti saat release readiness.
- **REQ-RLS-003**: Aplikasi Kotlin existing hanya boleh masuk
  `maintenance-only` setelah flow inti Flutter tervalidasi.
- **REQ-RLS-004**: Rollback trigger harus ditetapkan sebelum release final.
- **CON-RLS-001**: Dokumen ini bersifat opsional selama tim belum memformalkan
  strategi release.
- **GUD-RLS-001**: Jika dokumen ini dipakai, gunakan gate yang sama dengan parity
  validation matrix sebagai fondasi cutover.

## 4. Interfaces & Data Contracts

### 4.1 Entry Criteria Contract

| Field | Keterangan |
| --- | --- |
| `p0Validated` | seluruh P0 tervalidasi |
| `majorDefectsOpen` | jumlah defect major terbuka |
| `blockerDefectsOpen` | jumlah defect blocker terbuka |
| `uatStatus` | hasil UAT internal |
| `specPlanQaReady` | paket spec, plan, dan QA plan tersedia |

### 4.2 Release Stages

| Tahap | Tujuan |
| --- | --- |
| Internal sign-off | parity perilaku diterima internal |
| UAT sign-off | usability dan hasil save diterima pengguna internal |
| Release readiness | build, risk log, dan evidence siap |
| Maintenance-only handover | Kotlin existing masuk mode maintenance-only |

### 4.3 Rollback Triggers

- hasil simpan tidak muncul di gallery publik pada skenario utama
- permission flow gagal pada API target utama
- canvas hilang saat save gagal
- performa startup atau workspace jauh di bawah target PRD

## 5. Acceptance Criteria

- **AC-RLS-001**: Given parity validation belum selesai, When cutover ditinjau,
  Then cutover belum boleh dilanjutkan.
- **AC-RLS-002**: Given defect blocker atau major masih terbuka, When release
  readiness dinilai, Then sign-off ditahan.
- **AC-RLS-003**: Given Flutter Android sudah tervalidasi pada flow inti, When
  keputusan maintenance-only dibuat, Then status app Kotlin dapat diubah.

## 6. Test Automation Strategy

- **Test Levels**: Mengacu pada artefak test dan QA yang sudah dibangun dari
  paket spec utama
- **Frameworks**: Mengikuti tool planning dan QA
- **Test Data Management**: Menggunakan evidence hasil parity, QA, dan UAT
- **CI/CD Integration**: Build release readiness harus merujuk ke hasil validasi
  yang lolos
- **Coverage Requirements**: Tidak menambah rule coverage baru; mengonsumsi
  coverage dari artefak QA utama
- **Performance Testing**: Mengacu pada gate performa dari parity validation
  matrix

## 7. Rationale & Context

Dokumen ini sengaja dipisah dari spec wajib agar fase `Specification` tetap
fokus pada perilaku produk dan kontrak teknis. Namun, jika tim ingin menata
transisi release dengan disiplin tinggi, cutover process perlu didokumentasikan.

## 8. Dependencies & External Integrations

### External Systems

- **EXT-RLS-001**: Baseline aplikasi Kotlin existing
- **EXT-RLS-002**: Build Flutter Android kandidat rilis

### Third-Party Services

- **SVC-RLS-001**: Tidak ada service wajib khusus untuk cutover process

### Infrastructure Dependencies

- **INF-RLS-001**: Artefak build, risk log, dan evidence QA/UAT

### Data Dependencies

- **DAT-RLS-001**: Hasil parity validation dan status defect

### Technology Platform Dependencies

- **PLT-RLS-001**: Environment release target Android yang disepakati tim

### Compliance Dependencies

- **COM-RLS-001**: Tidak ada handover maintenance-only tanpa sign-off internal

## 9. Examples & Edge Cases

```text
Edge case:
Flutter build terlihat stabil di demo, tetapi permission flow gagal di API 27.
Hasil yang benar = rollback trigger aktif dan cutover ditunda.
```

## 10. Validation Criteria

- Dokumen ini jelas ditandai opsional
- Entry criteria konsisten dengan parity validation matrix
- Rollback trigger menyebut flow inti yang paling berisiko

## 11. Related Specifications / Further Reading

- [Spec Process Parity Validation Matrix](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/process/spec-process-parity-validation-matrix.md)
- [Spec Architecture Flutter Android Target](D:/AndroidProject/tandatangandigitalkt-master/tandatangandigitalkt-master/spec/architecture/spec-architecture-flutter-android-target.md)

