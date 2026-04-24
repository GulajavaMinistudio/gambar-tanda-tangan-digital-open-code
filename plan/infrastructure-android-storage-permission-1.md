---
goal: Implementasi infrastructure adapters — storage, MediaStore, permission handling per API range Android
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-31
owner: Implementation Architect
status: Completed
tags:
  - infrastructure
  - android
  - storage
  - mediastore
  - permissions
  - platform-adapter
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->
Dokumen ini menetapkan rencana implementasi untuk infrastructure layer —
adapter platform Android yang mengimplementasikan gateway interfaces yang
didefinisikan pada Plan 5 (Application Layer).

Ini adalah **area dengan risiko tertinggi** karena harus menangani 3 cabang
API Android yang berbeda (21-28, 29-32, 33+), masing-masing dengan strategi
storage dan permission yang berbeda.

## 1. Requirements & Constraints

- **REQ-001**: API 21-28: save ke shared public pictures path + permission
  storage legacy bila belum granted (REQ-INF-004).
- **REQ-002**: API 29-32: save via MediaStore, tidak meminta broad storage
  permission untuk create own media (REQ-INF-005).
- **REQ-003**: API 33+: save via MediaStore, tidak meminta
  `READ_MEDIA_IMAGES` untuk create own media (REQ-INF-006).
- **REQ-004**: File hasil harus disimpan ke `Pictures/TTD_Digital`
  (REQ-INF-002).
- **REQ-005**: Permission hanya diminta saat save, bukan saat startup atau
  buka workspace (CON-INF-002).
- **REQ-006**: Satu aksi simpan menghasilkan satu file logis
  (REQ-INF-001, REQ-INF-010).
- **REQ-007**: Hasil sukses mengembalikan `finalFileName` dan `resultUri`
  (REQ-INF-007).
- **REQ-008**: Save gagal tidak boleh menghapus isi canvas (REQ-INF-008).
- **REQ-009**: UI tidak boleh menangani branching API level (REQ-INF-009) —
  semua branch ada di infrastructure.
- **SEC-001**: Permission harus menggunakan API resmi Android, bukan bypass.
- **SEC-002**: File path tidak boleh di-compose dari user input mentah —
  gunakan `MediaStore` atau sanitized path.
- **CON-001**: Error platform harus diterjemahkan ke `SaveFailureReason`
  taxonomy sebelum mencapai UI (CON-INF-003).
- **CON-002**: Save flow tidak boleh bergantung pada private app directory
  sebagai lokasi final (CON-INF-001).
- **CON-003**: `minSdk` dan `targetSdk` mengikuti default Flutter
  (CON-INF-004).
- **GUD-001**: Gunakan mekanisme penulisan aman agar file setengah jadi tidak
  terekspos ke gallery (GUD-INF-001).
- **GUD-002**: Sediakan verifier visibilitas hasil untuk acceptance testing
  (GUD-INF-002).

## 2. Implementation Steps

### Implementation Phase 1 — Permission Gateway Implementation

- GOAL-001: Mengimplementasikan `PermissionGateway` yang menangani permission
  logic per API range tanpa mengekspos detail API level ke layer atas.

| Task     | Description                                                                                                                                                                                                                                                                                                                              | Completed | Date       |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Tambahkan `permission_handler` package ke `pubspec.yaml`. Ini adalah Flutter plugin standar industri untuk permission management. Jalankan `flutter pub get`.                                                                                                                                                                            | ✅         | 2026-03-31 |
| TASK-002 | Buat file `lib/src/features/signature_workspace/infrastructure/permission_gateway_impl.dart`. Implementasi class `PermissionGatewayImpl implements PermissionGateway`.                                                                                                                                                                   | ✅         | 2026-03-31 |
| TASK-003 | Implementasi `checkSavePermission()`: (a) Deteksi API level via `Platform` atau `DeviceInfoPlugin`. (b) API 29+: return `granted` langsung (create own media tidak butuh broad permission). (c) API 21-28: check `Permission.storage` status. Map ke `PermissionStatus` enum dari application layer.                                     | ✅         | 2026-03-31 |
| TASK-004 | Implementasi `requestSavePermission()`: (a) API 29+: return `granted` langsung. (b) API 21-28: request `Permission.storage`. (c) Detect permanently denied state. Map semua hasil ke `PermissionStatus` enum.                                                                                                                            | ✅         | 2026-03-31 |
| TASK-005 | Buat unit test `test/features/signature_workspace/infrastructure/permission_gateway_impl_test.dart` dengan mock `permission_handler`. Test: (a) API 33 → selalu granted, (b) API 29 → selalu granted, (c) API 27 + storage granted → granted, (d) API 27 + storage denied → denied, (e) API 27 + permanently denied → permanentlyDenied. | ✅         | 2026-03-31 |

### Implementation Phase 2 — MediaStore Storage Gateway (API 29+)

- GOAL-002: Mengimplementasikan `MediaStorageGateway` untuk API 29+ yang
  menggunakan MediaStore secara langsung.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                               | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-006 | Buat method channel atau gunakan plugin yang mendukung MediaStore insert. Evaluasi opsi: (a) `image_gallery_saver_plus` atau (b) custom platform channel ke Android Kotlin/Java. Pilihan harus mendukung `RELATIVE_PATH`, `DISPLAY_NAME`, dan `MIME_TYPE`.                                                                                                                                                                                | ✅         | 2026-03-31 |
| TASK-007 | Buat file `lib/src/features/signature_workspace/infrastructure/media_storage_gateway_impl.dart`. Implementasi class `MediaStorageGatewayImpl implements MediaStorageGateway`.                                                                                                                                                                                                                                                             | ✅         | 2026-03-31 |
| TASK-008 | Implementasi `saveImage()` untuk API 29+: (a) Buat ContentValues: `DISPLAY_NAME = fileName`, `MIME_TYPE = mimeType`, `RELATIVE_PATH = Pictures/TTD_Digital`. (b) Insert ke MediaStore via `ContentResolver.insert()`. (c) Write bytes ke output stream. (d) Jika menggunakan `IS_PENDING` (API 29+), set ke 0 setelah write selesai untuk atomic publish. (e) Return `StorageResult` dengan `finalFileName`, `outputFormat`, `resultUri`. | ✅         | 2026-03-31 |
| TASK-009 | Implementasi `fileExists()`: query MediaStore untuk file dengan nama yang sama di `Pictures/TTD_Digital`. Return `true` jika ada.                                                                                                                                                                                                                                                                                                         | ✅         | 2026-03-31 |
| TASK-010 | Implementasi error handling: wrap semua platform exceptions. Map ke `SaveFailureReason`: `PlatformException('PERMISSION_DENIED')` → `permissionDenied`, IO errors → `mediaWriteFailed`, MediaStore insert failure → `mediaInsertFailed`.                                                                                                                                                                                                  | ✅         | 2026-03-31 |

### Implementation Phase 3 — Legacy Storage (API 21-28)

- GOAL-003: Mengimplementasikan fallback storage untuk API 21-28 yang
  menggunakan file system langsung + media scanning.

| Task     | Description                                                                                                                                                                                                                                                                                                           | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-011 | Implementasi save flow untuk API 21-28 di `MediaStorageGatewayImpl`: (a) Get external storage `Pictures/TTD_Digital` directory path. (b) Create directory jika belum ada. (c) Write file bytes langsung ke file system. (d) Trigger media scan via `MediaScannerConnection.scanFile()` agar file terlihat di gallery. | ✅         | 2026-03-31 |
| TASK-012 | Implementasi `fileExists()` untuk API 21-28: cek file existence langsung di file system path `Pictures/TTD_Digital/fileName`.                                                                                                                                                                                         | ✅         | 2026-03-31 |
| TASK-013 | Implementasi error handling legacy: IO exceptions → map ke `SaveFailureReason`. Permission error → `permissionDenied`. Directory creation failure → `storageUnavailable`.                                                                                                                                             | ✅         | 2026-03-31 |

### Implementation Phase 4 — Time Provider Implementation

- GOAL-004: Mengimplementasikan `TimeProvider` konkret.

| Task     | Description                                                                                                                                                                                                                                                              | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-014 | Buat file `lib/src/features/signature_workspace/infrastructure/time_provider_impl.dart`. Implementasi class `TimeProviderImpl implements TimeProvider` dengan method `DateTime now() => DateTime.now()`. Ini sangat sederhana tetapi penting untuk testability use case. | ✅         | 2026-03-31 |
| TASK-015 | Buat unit test: verify `TimeProviderImpl.now()` mengembalikan `DateTime` yang dekat dengan waktu aktual.                                                                                                                                                                 | ✅         | 2026-03-31 |

### Implementation Phase 5 — Media Visibility Verifier

- GOAL-005: Mengimplementasikan verifier untuk acceptance testing —
  memastikan file terlihat di gallery.

| Task     | Description                                                                                                                                                                                                                                                                                         | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-016 | Buat file `lib/src/features/signature_workspace/infrastructure/media_visibility_verifier.dart`. Implementasi class `MediaVisibilityVerifier` dengan method `Future<bool> isVisible(String fileName, Duration timeout)` yang melakukan polling query MediaStore sampai file terdeteksi atau timeout. | ✅         | 2026-03-31 |
| TASK-017 | Timeout default: 10 detik (sesuai target PRD §7.3). Jika timeout tercapai tanpa visibility, kembalikan `false` (untuk di-map ke `mediaIndexingTimeout`).                                                                                                                                            | ✅         | 2026-03-31 |

### Implementation Phase 6 — Platform Channel (jika diperlukan)

- GOAL-006: Membuat platform channel Android jika plugin existing tidak
  memenuhi kebutuhan MediaStore spec.

| Task     | Description                                                                                                                                                                                                                                              | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-018 | Evaluasi apakah plugin existing (`image_gallery_saver_plus` atau equivalent) mendukung: (a) `RELATIVE_PATH` setting, (b) `IS_PENDING` untuk atomic write, (c) collision detection. Jika YA → gunakan plugin. Jika TIDAK → buat custom platform channel.  | ✅         | 2026-03-31 |
| TASK-019 | Jika custom channel diperlukan: buat file `android/app/src/main/kotlin/.../MediaStoreChannel.kt` (atau Java). Implementasi MethodChannel `ttd_digital/media_store` dengan methods: `saveToMediaStore`, `fileExistsInMediaStore`, `checkMediaVisibility`. | ✅         | 2026-03-31 |
| TASK-020 | Jika custom channel dibuat: buat Flutter-side handler di `lib/src/features/signature_workspace/infrastructure/media_store_channel.dart` yang wrap MethodChannel calls.                                                                                   | ✅         | 2026-03-31 |

### Implementation Phase 7 — Infrastructure Barrel & Verifikasi

- GOAL-007: Memastikan infrastructure layer lengkap, error handling komprehensif,
  dan siap diintegrasikan.

| Task     | Description                                                                                                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-021 | Buat barrel export `lib/src/features/signature_workspace/infrastructure/infrastructure.dart`.                                                                                                                                                                                                                               | ✅         | 2026-03-31 |
| TASK-022 | Buat integration test `test/features/signature_workspace/infrastructure/media_storage_gateway_impl_test.dart`: test dengan mock platform channel. Scenarios: (a) save sukses API 33, (b) save sukses API 29, (c) save sukses API 27, (d) collision detected → resolver dipanggil, (e) write failure → proper error mapping. | ✅         | 2026-03-31 |
| TASK-023 | Jalankan `flutter analyze` — 0 issues di infrastructure layer.                                                                                                                                                                                                                                                              | ✅         | 2026-03-31 |
| TASK-024 | Jalankan semua tests — verify pass rate 100%.                                                                                                                                                                                                                                                                               | ✅         | 2026-03-31 |

## 3. Alternatives

- **ALT-001**: Menggunakan hanya `path_provider` + direct file write untuk
  semua API levels. Tidak dipilih karena tidak kompatibel dengan scoped
  storage (API 29+) dan file tidak akan terlihat di gallery modern.
- **ALT-002**: Menggunakan `image_gallery_saver` (tanpa _plus). Tidak dipilih
  karena kurang aktif di-maintain dan mungkin tidak mendukung `IS_PENDING`.
- **ALT-003**: Membuat semua logic di Kotlin native dan hanya expose satu
  method channel. Dipertimbangkan sebagai fallback jika plugin tidak memenuhi
  kebutuhan (TASK-018).

## 4. Dependencies

- **DEP-001**: Plan 5 (Application Use Cases) — gateway interfaces.
- **DEP-002**: Plan 4 (Domain Core Layer) — `SaveFailureReason`, `ExportFormat`.
- **DEP-003**: `permission_handler` — plugin permission management.
- **DEP-004**: `device_info_plus` — untuk deteksi API level Android.
- **DEP-005**: Plugin MediaStore atau custom platform channel (ditentukan
  pada TASK-018).

## 5. Files

- **FILE-001**: `lib/src/features/signature_workspace/infrastructure/permission_gateway_impl.dart`
- **FILE-002**: `lib/src/features/signature_workspace/infrastructure/media_storage_gateway_impl.dart`
- **FILE-003**: `lib/src/features/signature_workspace/infrastructure/time_provider_impl.dart`
- **FILE-004**: `lib/src/features/signature_workspace/infrastructure/media_visibility_verifier.dart`
- **FILE-005**: `lib/src/features/signature_workspace/infrastructure/infrastructure.dart`
- **FILE-006**: `android/app/src/main/kotlin/.../MediaStoreChannel.kt`
  (conditional — hanya jika custom channel diperlukan).
- **FILE-007**: `lib/src/features/signature_workspace/infrastructure/media_store_channel.dart`
  (conditional).

## 6. Testing

- **TEST-001**: `PermissionGatewayImpl` — 5 scenarios: API 33 granted,
  API 29 granted, API 27 granted/denied/permanentlyDenied.
- **TEST-002**: `MediaStorageGatewayImpl` — save sukses per 3 API range,
  collision detection, error mapping.
- **TEST-003**: `TimeProviderImpl` — returns valid DateTime.
- **TEST-004**: `MediaVisibilityVerifier` — visible before timeout → true,
  not visible → false after timeout.
- **TEST-005**: Error mapping komprehensif — setiap `PlatformException`
  ter-map ke `SaveFailureReason` yang benar.
- **TEST-006**: `flutter analyze` — 0 issues.

## 7. Risks & Assumptions

- **RISK-001**: Plugin `permission_handler` atau MediaStore plugin mungkin
  tidak mendukung semua API range. Mitigasi: evaluasi pada TASK-018 dan
  fallback ke custom platform channel.
- **RISK-002**: `IS_PENDING` flag pada MediaStore API 29+ memerlukan handling
  khusus. Mitigasi: implementasi atomic write pattern.
- **RISK-003**: Media scanning pada API 21-28 mungkin lambat. Mitigasi:
  `MediaVisibilityVerifier` dengan timeout 10s.
- **RISK-004**: Testing integration pada real device diperlukan untuk
  verifikasi API range — emulator mungkin tidak mencukupi. Mitigasi:
  device matrix testing pada Plan 13.
- **ASSUMPTION-001**: Default Flutter `minSdkVersion` saat ini >= 21.
- **ASSUMPTION-002**: Gallery app bawaan Android akan mendeteksi file yang
  ditulis ke `Pictures/TTD_Digital` melalui MediaStore atau media scan.
- **ASSUMPTION-003**: Custom platform channel hanya diperlukan jika evaluasi
  plugin gagal — ini bersifat conditional.

## 8. Related Specifications / Further Reading

- [Spec Infrastructure Android Storage](../spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md) — §4.1 API Range Strategy, §4.2 Required Interfaces, §4.3 Storage Response Contract, §4.4 Error Taxonomy
- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §4.3 Gateway Contracts, §CON-ARC-002
- [Spec Process Parity Validation Matrix](../spec/process/spec-process-parity-validation-matrix.md) — §4.3 Storage gate, §REQ-VAL-006 Device matrix
