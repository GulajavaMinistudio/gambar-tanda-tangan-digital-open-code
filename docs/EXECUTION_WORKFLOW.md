# Phased Execution Workflow — Tanda Tangan Digital Flutter

**Last Updated**: March 29, 2026

## Overview

Dokumen ini mendefinisikan **phased execution strategy** untuk implementasi
fitur pada project TTDigital. Setiap phase dieksekusi secara inkremental
dengan testing dan checkpoint gates.

## Core Principles

1. **Incremental Delivery**: Pecah fitur menjadi phase kecil yang bisa ditest
2. **Checkpoint Gates**: Verifikasi kualitas sebelum lanjut ke phase berikutnya
3. **User Approval**: Dapatkan konfirmasi eksplisit sebelum lanjut
4. **Fail Fast**: Tangkap issue sedini mungkin

## Workflow Diagram

```mermaid
flowchart LR
    A[Implement Phase] --> B[Run Dart Analyzer]
    B --> C{Errors?}
    C -->|Yes| A
    C -->|No| D[Run Tests]
    D --> E{Pass?}
    E -->|No| A
    E -->|Yes| F[Notify User]
    F --> G{User Approval?}
    G -->|No| H[Revise]
    H --> A
    G -->|Yes| I[Next Phase]
```

## Plan Execution Order

Project ini memiliki **13 plan documents** yang harus dieksekusi **secara
sequential**. Setiap plan terdiri dari beberapa phase.

```text
Plan 1: Project Foundation        (~20 tasks)
    ↓
Plan 2: Theme & Design System     (~22 tasks)
    ↓
Plan 3: Navigation & Routing      (~18 tasks)
    ↓
Plan 4: Domain Core Layer         (~25 tasks)
    ↓
Plan 5: Application Use Cases     (~20 tasks)
    ↓
Plan 6: Android Storage/Permission (~22 tasks)
    ↓
Plan 7: Splash Screen             (~15 tasks)
    ↓
Plan 8: Main Menu                 (~20 tasks)
    ↓
Plan 9: Signature Workspace       (~45 tasks)
    ↓
Plan 10: Color Picker             (~15 tasks)
    ↓
Plan 11: Save Dialog & Export     (~25 tasks)
    ↓
Plan 12: Help & About            (~22 tasks)
    ↓
Plan 13: Integration & QA        (~22 tasks)

Total: ~291 tasks across 77 phases
```

## Phase Structure

### Standard Phases Per Plan

| Phase       | Focus        | Typical Tasks                            |
| ----------- | ------------ | ---------------------------------------- |
| **Phase 1** | Setup        | Folder structure, imports, konfigurasi   |
| **Phase 2** | Domain/Logic | Value objects, business rules, use cases |
| **Phase 3** | State        | Cubit implementation, state definitions  |
| **Phase 4** | UI           | Widget implementation, layout, styling   |
| **Phase 5** | Integration  | Wiring Cubit ↔ UI, DI setup              |
| **Phase N** | Polish       | Edge cases, responsive, accessibility    |

### Checkpoint Gates

Setelah setiap phase, jalankan verifikasi:

```bash
# 1. Static Analysis
dart analyze lib/src/features/<feature>/

# 2. Run Tests
flutter test --reporter=expanded

# 3. Visual Verification (jika UI phase)
flutter run  # Manual check pada device/emulator
```

## Implementation Guide

### Planning Document Template

Setiap plan di folder `plan/` sudah memiliki struktur:

```markdown
## Implementation Steps

### Implementation Phase N — [Goal]

| #   | Task             | Spec Ref | Completed | Date |
| --- | ---------------- | -------- | --------- | ---- |
| 1   | Task description | REQ-xxx  | ☐         | —    |
```

### Progress Tracking

Setelah menyelesaikan setiap task:

1. Centang kolom `Completed` (☐ → ☑)
2. Isi kolom `Date` dengan tanggal penyelesaian
3. Jalankan checkpoint gate jika sudah selesai satu phase

### Per-Phase Checkpoint Notes

Setelah setiap phase, catat di plan document:

```markdown
> **Checkpoint Gate N**: Phase N selesai.
> - `dart analyze`: ✅ No issues
> - `flutter test`: ✅ All pass (X tests)
> - User approval: ✅ Lanjut ke Phase N+1
```

## Communication Protocol

### Setelah Setiap Phase

1. **Report Deliverables**: Daftar apa yang diimplementasi
2. **Show Test Results**: Sertakan output `dart analyze` dan test
3. **Ask for Approval**: "Lanjut ke Phase N+1?"

### User Response Options

| Response           | Action                            |
| ------------------ | --------------------------------- |
| "Ya" / "Lanjut"    | Proceed ke phase berikutnya       |
| "Tidak" / "Revisi" | Lakukan perubahan sesuai feedback |
| "Stop"             | Pause implementasi                |

## Plan Transition Protocol

Saat selesai satu plan dan akan lanjut ke plan berikutnya:

1. Pastikan **semua task** dalam plan sudah tercentang
2. Jalankan full test suite: `flutter test --reporter=expanded`
3. Update `AGENTS.md` tabel completed features (jika applicable)
4. Update session memory dengan rekap plan yang selesai
5. Baca plan berikutnya secara menyeluruh sebelum mulai coding

## Benefits

- **Reduced Risk**: Issue tertangkap dini sebelum cascading
- **Better Control**: User bisa pause atau adjust di checkpoint mana pun
- **Clear Progress**: Milestone dan completion status terlihat jelas
- **Quality Gates**: Tidak ada phase yang lanjut tanpa passing tests

## Related Documents

- [Development Workflow](DEVELOPMENT_WORKFLOW.md) — Git dan code quality
- [Testing Guide](TESTING_GUIDE.md) — Testing strategies per layer
- [Architecture Patterns](ARCHITECTURE_PATTERNS.md) — Code patterns
