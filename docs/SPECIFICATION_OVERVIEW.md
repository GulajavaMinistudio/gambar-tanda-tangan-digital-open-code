# Specification Overview — Tanda Tangan Digital Flutter

Dokumen ini merangkum **8 Technical Specifications** yang menjadi blueprint
teknis migrasi aplikasi Tanda Tangan Digital dari Android native (Kotlin) ke
Flutter Android. Semua spec berada di folder `spec/` dan disusun berdasarkan
domain boundary.

**Last Updated**: March 29, 2026

## Status: Semua Spec Selesai (Normalized for Planning Final)

## Dependency Map

```mermaid
graph TD
    A["SPEC-ARC: Architecture"] --> C["SPEC-CAN: Canvas & Export"]
    A --> D["SPEC-FLW: Feature Parity & Flows"]
    A --> E["SPEC-VIS: Visual Direction"]
    A --> F["SPEC-INF: Storage & Permissions"]
    B["SPEC-VIS: Visual Direction"] --> D
    C --> G["SPEC-PAR: Parity Validation"]
    D --> G
    F --> G
    G --> H["SPEC-REL: Release Cutover"]
```

## Spec Index

### Foundation Layer

| Spec         | File                                                                                                              | Scope                                                                                                  |
| ------------ | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| **SPEC-ARC** | [`spec-architecture-flutter-android-target.md`](../spec/architecture/spec-architecture-flutter-android-target.md) | 4-layer Clean Architecture, folder structure, gateway contracts, DTOs, BLoC Cubit, responsive strategy |
| **SPEC-VIS** | [`spec-design-visual-direction-and-wireframes.md`](../spec/design/spec-design-visual-direction-and-wireframes.md) | Visual direction "Digital Atelier", design tokens, wireframes smartphone/tablet, Material 3            |

### Core Business Logic

| Spec         | File                                                                                                                                          | Scope                                                                                | Depends On         |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | ------------------ |
| **SPEC-FLW** | [`spec-design-feature-parity-and-user-flows.md`](../spec/design/spec-design-feature-parity-and-user-flows.md)                                 | Flow matrix, surface inventory, parity behavior mapping Kotlin→Flutter, edge-to-edge | SPEC-ARC, SPEC-VIS |
| **SPEC-CAN** | [`spec-design-signature-canvas-and-export.md`](../spec/design/spec-design-signature-canvas-and-export.md)                                     | Canvas behavior, color presets, export rules (JPG/PNG), filename normalization       | SPEC-ARC           |
| **SPEC-INF** | [`spec-infrastructure-android-storage-media-permissions.md`](../spec/infrastructure/spec-infrastructure-android-storage-media-permissions.md) | Android storage API, MediaStore, permission flow, error taxonomy                     | SPEC-ARC           |

### Process & Validation

| Spec         | File                                                                                                                     | Scope                                                     | Depends On                   |
| ------------ | ------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------- | ---------------------------- |
| **SPEC-PAR** | [`spec-process-parity-validation-matrix.md`](../spec/process/spec-process-parity-validation-matrix.md)                   | Parity checklist Kotlin vs Flutter, traceability, QA gate | SPEC-FLW, SPEC-CAN, SPEC-INF |
| **SPEC-REL** | [`spec-process-release-cutover-kotlin-to-flutter.md`](../spec/process/spec-process-release-cutover-kotlin-to-flutter.md) | Release cutover strategy, rollback plan (Conditional)     | SPEC-PAR                     |

### Deferred

| Spec         | File                                                                                | Scope                                           | Status   |
| ------------ | ----------------------------------------------------------------------------------- | ----------------------------------------------- | -------- |
| **SPEC-TEL** | [`spec-schema-telemetry-events.md`](../spec/schema/spec-schema-telemetry-events.md) | Telemetry event schema (future-phase reference) | Deferred |

## Key Design Decisions

| Decision                              | Detail                                                                                      | Spec               |
| ------------------------------------- | ------------------------------------------------------------------------------------------- | ------------------ |
| **4-Layer Clean Architecture**        | `presentation → application → domain → infrastructure` — dependency hanya mengarah ke dalam | SPEC-ARC           |
| **BLoC Cubit**                        | State management resmi, tanpa `get_it` atau service locator                                 | SPEC-ARC           |
| **Portrait-Only**                     | Semua surface v1 portrait-only, termasuk tablet                                             | SPEC-ARC, SPEC-FLW |
| **ScreenUtil Terbatas**               | Hanya helper font/spacing/radius token, bukan fondasi layout                                | SPEC-ARC, SPEC-VIS |
| **Responsive via Flutter Native**     | `LayoutBuilder` + `MediaQuery.sizeOf` sebagai fondasi layout                                | SPEC-ARC           |
| **Permission Lazy**                   | Diminta hanya saat aksi simpan dijalankan                                                   | SPEC-FLW, SPEC-INF |
| **Post-Save Canvas Preserved**        | Canvas tetap setelah simpan sukses                                                          | SPEC-CAN           |
| **Collision Suffix**                  | `_yyyyMMdd_HHmmss` ditambahkan saat filename collision                                      | SPEC-CAN           |
| **Behavioral Parity > Visual Parity** | Flow inti wajib setara, visual boleh dimodernisasi                                          | SPEC-FLW           |
| **Edge-to-Edge Aware**                | Safe area & system insets wajib ditangani                                                   | SPEC-ARC, SPEC-FLW |
| **Telemetry Deferred**                | Tidak masuk current planning cycle                                                          | SPEC-TEL           |

## Coverage Summary

| Metric                      |                                          Count                                           |
| --------------------------- | :--------------------------------------------------------------------------------------: |
| Spec Documents              |                        8 (6 mandatory, 1 conditional, 1 deferred)                        |
| Acceptance Criteria (total) |                                  ~40+ across all specs                                   |
| Gateway Interfaces          |              4 (Permission, MediaStorage, TimeProvider, FileNameSanitizer)               |
| Required DTOs               | 6 (SaveRequest, SaveResponse, SaveFailureReason, WorkspaceState, CubitState, Breakpoint) |
| Surface Inventory           |  9 (Splash, MainMenu, Workspace×2, ColorPicker, SaveDialog, Help, About, DesignSystem)   |
| Plan Documents              |                             13 (291 tasks across 77 phases)                              |

## Recommended Execution Order

Sesuai dependency dan SDLC workflow (**Plan → Code → Test** per plan):

| Urutan | Plan                         | Task Count | Bisa Paralel? |
| :----: | ---------------------------- | :--------: | :-----------: |
|   1    | Project Foundation           |    ~20     |       —       |
|   2    | Theme & Design System        |    ~22     |       —       |
|   3    | Navigation & Routing         |    ~18     |       —       |
|   4    | Domain Core Layer            |    ~25     |       —       |
|   5    | Application Use Cases        |    ~20     |       —       |
|   6    | Android Storage & Permission |    ~22     |       —       |
|   7    | Splash Screen                |    ~15     |       —       |
|   8    | Main Menu                    |    ~20     |       —       |
|   9    | Signature Workspace Canvas   |    ~45     |       —       |
|   10   | Color Picker                 |    ~15     |       —       |
|   11   | Save Dialog & Export         |    ~25     |       —       |
|   12   | Help & About Surfaces        |    ~22     |       —       |
|   13   | Integration, Responsive, QA  |    ~22     |       —       |

> **Catatan**: Plans bersifat **sequential** — Plan N+1 bergantung pada output Plan N.

## Cara Membaca Setiap Spec

Setiap spec document mengikuti struktur yang konsisten:

1. **Introduction** — Konteks dan purpose
2. **Purpose & Scope** — Batasan jelas apa yang di-cover dan tidak
3. **Definitions** — Glossary istilah teknis
4. **Requirements, Constraints & Guidelines** — REQ/CON/GUD codes
5. **Interfaces & Data Contracts** — Entity, DTO, gateway, file structure
6. **Acceptance Criteria** — AC codes untuk validasi
7. **Test Automation Strategy** — Coverage target
8. **Rationale & Context** — Alasan di balik design decisions
9. **Dependencies** — Internal dan external dependencies

## Catatan Deviasi Spec yang Disengaja

Beberapa plan membuat keputusan yang **sengaja berbeda** dari spec:

1. **FileNameSanitizer** → Domain value objects (bukan gateway interface)
2. **SaveFailureReason** → 9 nilai (diperluas dari 7 di spec)
3. **ImageExporter** → Gateway interface ke-5 (di luar spec §4.3)
4. **WorkspaceState** → Konsolidasi UI state + Cubit state
5. **ResponsiveBreakpoint** → `DeviceCategory` enum + `LayoutTokens` class

Detail lengkap deviasi terdokumentasi di `MIGRATION-HANDOFF.md` §Catatan Deviasi.

## Related Documents

- [Migration Handoff](../MIGRATION-HANDOFF.md) — Konteks project, SDLC status, dan instruksi AI
- [PRD](prd-draft-migrasi-kotlin-ke-flutter.md) — Product Requirements Document
- [Design System](mockups/verity_flow/DESIGN.md) — Design tokens "Digital Atelier"
- [Mockup Review](review-mockup-vs-spec-v1.md) — Cross-check mockup vs spec (Approved v3.0)
