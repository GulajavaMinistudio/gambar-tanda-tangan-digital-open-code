---
goal: Implementasi application layer — use cases, DTOs, gateway interfaces (ports)
version: 1.0
date_created: 2026-03-28
last_updated: 2026-03-30
owner: Implementation Architect
status: Completed
tags:
  - feature
  - application
  - use-cases
  - clean-architecture
  - gateway
  - dto
---

# Introduction

![Status: Completed](https://img.shields.io/badge/status-Completed-brightgreen)
<!-- markdownlint-disable -->

Dokumen ini menetapkan rencana implementasi untuk application layer. Layer ini
bertanggung jawab mengorkestrasi use cases, mendefinisikan gateway interfaces
(ports) untuk kebutuhan eksternal, dan menyediakan DTOs untuk komunikasi
antar-boundary.

Application layer **boleh bergantung ke domain**, tetapi **tidak boleh
bergantung ke Flutter UI atau detail platform** (CON-ARC-003). Semua interaksi
dengan detail eksternal harus melalui abstraksi (interface).

## 1. Requirements & Constraints

- **REQ-001**: Application layer hanya boleh berinteraksi dengan detail
  eksternal melalui abstraksi (CON-ARC-003).
- **REQ-002**: Gateway interfaces harus sesuai `spec-architecture` §4.3:
  `PermissionGateway`, `MediaStorageGateway`, `TimeProvider`,
  `FileNameSanitizer`. *(Lihat NOTE-SPEC-001 dan NOTE-SPEC-002 di bawah
  untuk deviasi yang disengaja.)*
- **REQ-003**: DTOs harus sesuai `spec-architecture` §4.4:
  `SaveSignatureRequest`, `SaveSignatureResponse`, `SaveFailureReason`,
  `WorkspaceUiState`, `WorkspaceCubitState`. *(Lihat NOTE-SPEC-003 di bawah
  untuk konsolidasi state.)*
- **REQ-004**: Save use case harus mengorkestrasi: validate → sanitize →
  check collision → export → save → return result.
- **REQ-005**: Permission hanya boleh diminta saat save dieksekusi
  (REQ-FLW-004).
- **REQ-006**: Save sukses tidak boleh mereset canvas (REQ-CAN-012).
- **REQ-007**: Save gagal tidak boleh menghapus isi canvas (REQ-CAN-013).
- **REQ-008**: Error platform harus diterjemahkan ke `SaveFailureReason`
  sebelum mencapai UI (CON-INF-003).
- **CON-001**: Tidak ada import `package:flutter/` atau plugin platform.
- **CON-002**: Satu aksi simpan menghasilkan satu file logis (REQ-INF-001,
  REQ-INF-010).
- **GUD-001**: Gunakan constructor injection untuk menyediakan gateway ke
  use case (GUD-ARC-001).
- **PAT-001**: Use cases mengembalikan `Result<T>` dari domain layer.

### Catatan Deviasi dari Spec

- **NOTE-SPEC-001**: `FileNameSanitizer` dari `spec-architecture` §4.3
  **tidak** diimplementasi sebagai gateway interface di application layer.
  Plan 4 (domain layer) mengimplementasi logika sanitasi sebagai domain value
  objects (`FileName`, `FileNameValidator`, `CollisionResolver`) karena ini
  adalah pure business rules. Application layer mengonsumsi value objects
  tersebut secara langsung.
- **NOTE-SPEC-002**: `ImageExporter` ditambahkan sebagai gateway interface
  ke-5 di luar daftar `spec-architecture` §4.3. Abstraksi ini diperlukan
  untuk capture canvas ke byte image sebelum disimpan, memisahkan rendering
  concern dari storage concern.
- **NOTE-SPEC-003**: `WorkspaceUiState` dan `WorkspaceCubitState` dari
  `spec-architecture` §4.4 dikonsolidasi menjadi satu class `WorkspaceState`
  di Plan 9 (presentation layer). Pada pola Cubit, state **adalah** UI state —
  keduanya disatukan dalam satu equatable state class yang melayani kebutuhan
  rendering dan manajemen Cubit sekaligus.

## 2. Implementation Steps

### Implementation Phase 1 — Gateway Interfaces (Ports)

- GOAL-001: Mendefinisikan semua abstraksi yang dibutuhkan use cases untuk
  berinteraksi dengan dunia luar.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                 | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-001 | Buat file `lib/src/features/signature_workspace/application/gateways/permission_gateway.dart`. Definisikan abstract class `PermissionGateway` dengan methods: `Future<PermissionStatus> checkSavePermission()`, `Future<PermissionStatus> requestSavePermission()`. Definisikan enum `PermissionStatus { granted, denied, permanentlyDenied }`.                                                                                                             | ✅         | 2026-03-30 |
| TASK-002 | Buat file `lib/src/features/signature_workspace/application/gateways/media_storage_gateway.dart`. Definisikan abstract class `MediaStorageGateway` dengan methods: `Future<bool> fileExists(String fullName)`, `Future<StorageResult> saveImage({required String fileName, required String extension, required List<int> bytes, required String mimeType})`. Definisikan `StorageResult` class dengan fields: `finalFileName`, `outputFormat`, `resultUri`. | ✅         | 2026-03-30 |
| TASK-003 | Buat file `lib/src/features/signature_workspace/application/gateways/time_provider.dart`. Definisikan abstract class `TimeProvider` dengan method: `DateTime now()`. Ini memungkinkan injection waktu untuk collision resolver dan testability.                                                                                                                                                                                                             | ✅         | 2026-03-30 |
| TASK-004 | Buat file `lib/src/features/signature_workspace/application/gateways/image_exporter.dart`. Definisikan abstract class `ImageExporter` dengan method: `Future<List<int>> exportCanvas({required ExportFormat format})`. Ini abstraksi proses capture canvas → raster → bytes.                                                                                                                                                                                | ✅         | 2026-03-30 |
| TASK-005 | Buat barrel export `lib/src/features/signature_workspace/application/gateways/gateways.dart` yang mengekspor semua gateway interfaces.                                                                                                                                                                                                                                                                                                                      | ✅         | 2026-03-30 |

### Implementation Phase 2 — DTOs (Data Transfer Objects)

- GOAL-002: Mendefinisikan DTOs untuk komunikasi antar-boundary sesuai
  spec §4.4.

| Task     | Description                                                                                                                                                                                                                                                                                                  | Completed | Date       |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------- | ---------- |
| TASK-006 | Buat file `lib/src/features/signature_workspace/application/dtos/save_signature_request.dart`. Definisikan class `SaveSignatureRequest` (extends Equatable) dengan fields: `rawFileName` (String), `exportFormat` (ExportFormat). Ini adalah DTO dari presentation ke application.                           | ✅         | 2026-03-30 |
| TASK-007 | Buat file `lib/src/features/signature_workspace/application/dtos/save_signature_response.dart`. Definisikan class `SaveSignatureResponse` (extends Equatable) dengan fields: `finalFileName` (String), `outputFormat` (ExportFormat), `resultUri` (String). Ini adalah DTO dari application ke presentation. | ✅         | 2026-03-30 |
| TASK-008 | Buat barrel export `lib/src/features/signature_workspace/application/dtos/dtos.dart`.                                                                                                                                                                                                                        | ✅         | 2026-03-30 |
| TASK-009 | Buat unit test `test/features/signature_workspace/application/dtos/save_signature_request_test.dart`: verify equality, construction, dan field values.                                                                                                                                                       | ✅         | 2026-03-30 |
| TASK-010 | Buat unit test `test/features/signature_workspace/application/dtos/save_signature_response_test.dart`: verify equality, construction, dan field values.                                                                                                                                                      | ✅         | 2026-03-30 |

### Implementation Phase 3 — Save Signature Use Case

- GOAL-003: Mengimplementasikan orkestrasi use case utama yang menjadi
  jantung save flow.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | Completed | Date       |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-011 | Buat file `lib/src/features/signature_workspace/application/save_signature_use_case.dart`. Definisikan class `SaveSignatureUseCase` dengan constructor injection: `PermissionGateway`, `MediaStorageGateway`, `TimeProvider`, `ImageExporter`, `FileNameValidator` (dari domain), `CollisionResolver` (dari domain).                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | ✅         | 2026-03-30 |
| TASK-012 | Implementasi method `Future<Result<SaveSignatureResponse>> execute(SaveSignatureRequest request)` dengan orkestrasi berikut: (1) Validate fileName via `FileNameValidator.validate()` → jika failure, return `Failure(emptyFileName)`. (2) Check permission via `PermissionGateway.checkSavePermission()` → jika belum granted, `requestSavePermission()` → jika denied, return `Failure(permissionDenied/permanentlyDenied)`. (3) Export canvas via `ImageExporter.exportCanvas()` → mendapatkan bytes. (4) Build final fileName: sanitized name + extension. (5) Check collision via `MediaStorageGateway.fileExists()` — jika ada, gunakan `CollisionResolver.resolve()`. (6) Save via `MediaStorageGateway.saveImage()` → return `Success(SaveSignatureResponse)` atau `Failure(reason)`. | ✅         | 2026-03-30 |
| TASK-013 | Buat unit test `test/features/signature_workspace/application/save_signature_use_case_test.dart` dengan mock gateways menggunakan `mocktail`. Test scenarios: (a) nama file kosong → `Failure(emptyFileName)`, (b) permission denied → `Failure(permissionDenied)`, (c) permission permanently denied → `Failure(permanentlyDenied)`, (d) save sukses tanpa collision → `Success(response)`, (e) save sukses dengan collision → verify suffix ditambahkan, (f) storage gagal → `Failure(mediaWriteFailed)`, (g) export gagal → `Failure(unknownFailure)`.                                                                                                                                                                                                                                     | ✅         | 2026-03-30 |
| TASK-014 | Verify unit test: pastikan **setiap scenario** menguji bahwa use case TIDAK mereset canvas state (REQ-CAN-012, REQ-CAN-013) — ini di-verify melalui assertion bahwa canvas-related methods tidak dipanggil setelah save.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      | ✅         | 2026-03-30 |

### Implementation Phase 4 — Clear Canvas Use Case

- GOAL-004: Mengimplementasikan use case untuk menghapus seluruh canvas.

| Task     | Description                                                                                                                                                                                                                                                                                                                                                          | Completed | Date       |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-015 | Buat file `lib/src/features/signature_workspace/application/clear_canvas_use_case.dart`. Definisikan class `ClearCanvasUseCase` dengan method `Result<void> execute()`. Use case ini sangat sederhana — hanya mengembalikan `Success(void)` yang menandakan presentation layer boleh mereset canvas ke empty state. Logika reset canvas sendiri ada di presentation. | ✅         | 2026-03-30 |
| TASK-016 | Buat unit test `test/features/signature_workspace/application/clear_canvas_use_case_test.dart`: verify selalu mengembalikan `Success`.                                                                                                                                                                                                                               | ✅         | 2026-03-30 |

### Implementation Phase 5 — Application Barrel Exports & Verifikasi

- GOAL-005: Memastikan application layer bersih, lengkap, dan dependency
  rules terpenuhi.

| Task     | Description                                                                                                                                                                                                             | Completed | Date       |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------- | ---------- |
| TASK-017 | Buat barrel export `lib/src/features/signature_workspace/application/application.dart` yang mengekspor gateways, dtos, dan use cases.                                                                                   | ✅         | 2026-03-30 |
| TASK-018 | Verifikasi: scan semua file di `application/` — pastikan TIDAK ada import `package:flutter/`, `dart:ui`, atau plugin platform. Hanya `dart:core`, `dart:async`, domain imports, dan `package:equatable` yang diizinkan. | ✅         | 2026-03-30 |
| TASK-019 | Jalankan `flutter test test/features/signature_workspace/application/` — semua tests pass.                                                                                                                              | ✅         | 2026-03-30 |
| TASK-020 | Jalankan `flutter analyze` — 0 issues di application layer.                                                                                                                                                             | ✅         | 2026-03-30 |

## 3. Alternatives

- **ALT-001**: Menggabungkan save use case langsung ke Cubit di presentation
  layer. Tidak dipilih karena melanggar SRP dan dependency rule — Cubit
  seharusnya hanya mengelola state UI, bukan orkestrasi bisnis.
- **ALT-002**: Menggunakan `Either<Failure, Success>` dari `dartz`. Tidak
  dipilih karena custom `Result<T>` dari domain lebih sederhana dan konsisten.
- **ALT-003**: Membuat satu gateway "mega-interface" yang menangani permission,
  storage, dan export. Tidak dipilih karena melanggar ISP (Interface
  Segregation Principle).

## 4. Dependencies

- **DEP-001**: Plan 4 (Domain Core Layer) — value objects, result types,
  failure reasons.
- **DEP-002**: Plan 1 (Project Foundation) — folder structure.
- **DEP-003**: `equatable` — untuk DTO equality.
- **DEP-004**: `mocktail` — untuk mock gateways pada unit tests.

## 5. Files

- **FILE-001**: `lib/src/features/signature_workspace/application/gateways/permission_gateway.dart`
- **FILE-002**: `lib/src/features/signature_workspace/application/gateways/media_storage_gateway.dart`
- **FILE-003**: `lib/src/features/signature_workspace/application/gateways/time_provider.dart`
- **FILE-004**: `lib/src/features/signature_workspace/application/gateways/image_exporter.dart`
- **FILE-005**: `lib/src/features/signature_workspace/application/gateways/gateways.dart`
- **FILE-006**: `lib/src/features/signature_workspace/application/dtos/save_signature_request.dart`
- **FILE-007**: `lib/src/features/signature_workspace/application/dtos/save_signature_response.dart`
- **FILE-008**: `lib/src/features/signature_workspace/application/dtos/dtos.dart`
- **FILE-009**: `lib/src/features/signature_workspace/application/save_signature_use_case.dart`
- **FILE-010**: `lib/src/features/signature_workspace/application/clear_canvas_use_case.dart`
- **FILE-011**: `lib/src/features/signature_workspace/application/application.dart`

## 6. Testing

- **TEST-001**: `SaveSignatureRequest` dan `SaveSignatureResponse` — equality
  dan construction.
- **TEST-002**: `SaveSignatureUseCase` — 7 scenarios: empty name, permission
  denied, permission permanently denied, success without collision, success
  with collision, storage failure, export failure.
- **TEST-003**: `ClearCanvasUseCase` — selalu `Success`.
- **TEST-004**: Import scan — 0 import terlarang di application layer.
- **TEST-005**: `flutter analyze` — 0 issues.

## 7. Risks & Assumptions

- **RISK-001**: Orkestrasi save use case memiliki banyak branching. Mitigasi:
  setiap branch memiliki dedicated unit test.
- **RISK-002**: `ImageExporter` interface mungkin perlu di-revisi saat
  Plan 11 (Save Dialog & Export) diimplementasi karena detail capture canvas.
  Mitigasi: interface dibuat cukup abstrak (hanya `bytes` output).
- **ASSUMPTION-001**: Canvas capture akan menghasilkan `List<int>` bytes yang
  bisa langsung ditulis ke storage.
- **ASSUMPTION-002**: Collision check hanya perlu nama file (bukan full path)
  karena lokasi simpan sudah fixed (`Pictures/TTD_Digital`).
- **ASSUMPTION-003**: `ClearCanvasUseCase` sengaja sederhana karena logika
  reset visual ada di widget/Cubit, bukan di domain.

## 8. Related Specifications / Further Reading

- [Spec Architecture Flutter Android Target](../spec/architecture/spec-architecture-flutter-android-target.md) — §4.3 Gateway Contracts, §4.4 DTOs
- [Spec Design Signature Canvas and Export](../spec/design/spec-design-signature-canvas-and-export.md) — §4.3 Save Form Contract, §4.5 Export Contract
- [Spec Infrastructure Android Storage](../spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md) — §4.2 Required Interfaces, §4.3 Storage Response Contract
- [Spec Design Feature Parity and User Flows](../spec/design/spec-design-feature-parity-and-user-flows.md) — §REQ-FLW-004 Permission timing
