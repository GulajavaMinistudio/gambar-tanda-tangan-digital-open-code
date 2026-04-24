# Architecture Patterns Guide — Tanda Tangan Digital Flutter

## Overview

Guide ini mencakup architectural patterns yang digunakan dalam project
**Tanda Tangan Digital Flutter (TTDigital)**, termasuk 4-layer Clean
Architecture, signature canvas pattern, export pipeline, state management
dengan BLoC Cubit, dan responsive layout strategy.

**Last Updated**: March 29, 2026

## Table of Contents

- [4-Layer Clean Architecture](#4-layer-clean-architecture)
- [Cubit State Management Pattern](#cubit-state-management-pattern)
- [Signature Canvas Pattern](#signature-canvas-pattern)
- [Export Pipeline Pattern](#export-pipeline-pattern)
- [Gateway & Adapter Pattern](#gateway--adapter-pattern)
- [Responsive Layout Pattern](#responsive-layout-pattern)
- [Navigation Pattern](#navigation-pattern)
- [Dependency Injection Pattern](#dependency-injection-pattern)

---

## 4-Layer Clean Architecture

Pattern utama arsitektur aplikasi. Dependency hanya boleh mengarah ke dalam.

### Layer Hierarchy

```text
┌─────────────────────────────────────────────┐
│            presentation                      │
│   (widgets, pages, Cubits, UI binding)       │
├─────────────────────────────────────────────┤
│            application                       │
│   (use cases, DTOs, orchestration)           │
├─────────────────────────────────────────────┤
│            domain                            │
│   (entities, value objects, business rules)  │
├─────────────────────────────────────────────┤
│            infrastructure                    │
│   (Android adapters, storage, platform)      │
└─────────────────────────────────────────────┘

Dependency direction: presentation → application → domain ← infrastructure
```

### Layer Responsibilities

| Layer            | Tanggung Jawab                                      | Boleh Import                   | Dilarang Import             |
| ---------------- | --------------------------------------------------- | ------------------------------ | --------------------------- |
| `presentation`   | Widget, page, dialog, Cubit, responsive composition | `application`                  | Android API, storage detail |
| `application`    | Use case orchestration, DTO mapping, state rules    | `domain`, gateway abstractions | Flutter UI, platform plugin |
| `domain`         | Business rules, value objects, result types         | Tidak ada (pure Dart)          | Flutter, Android, plugin    |
| `infrastructure` | Android adapter, MediaStore, permission handler     | `domain` contracts             | UI widgets                  |

### Folder Structure

```text
lib/
├── main.dart
└── src/
    ├── app/
    │   ├── app.dart
    │   ├── route_names.dart
    │   ├── theme/
    │   └── responsive/
    └── features/
        ├── splash/presentation/
        ├── main_menu/presentation/
        ├── signature_workspace/
        │   ├── presentation/
        │   ├── application/
        │   ├── domain/
        │   └── infrastructure/
        ├── help/presentation/
        └── about/presentation/
```

---

## Cubit State Management Pattern

BLoC Cubit digunakan untuk **semua** state management. Cubit dipilih karena
lebih sederhana dari full BLoC (tanpa event class terpisah).

### Pattern Dasar

```dart
/// Cubit mendefinisikan method intent-based (bukan event stream)
class WorkspaceCubit extends Cubit<WorkspaceState> {
  final SaveSignatureUseCase _saveUseCase;

  WorkspaceCubit({required SaveSignatureUseCase saveUseCase})
      : _saveUseCase = saveUseCase,
        super(const WorkspaceState.empty());

  void addStroke(Stroke stroke) {
    emit(state.copyWith(strokes: [...state.strokes, stroke]));
  }

  void clearCanvas() {
    emit(const WorkspaceState.empty());
  }

  Future<void> save(SaveSignatureRequest request) async {
    emit(state.copyWith(isSaving: true));
    final result = await _saveUseCase.execute(request);
    // Map result ke state...
  }
}
```

### State Design Rules

- State class menggunakan `Equatable` untuk comparison
- `copyWith()` pattern untuk immutable state updates
- Satu Cubit per fitur yang memiliki state independen
- Cubit **tidak boleh** memanggil platform API langsung

---

## Signature Canvas Pattern

Pattern untuk mengelola drawing canvas dengan `CustomPainter`.

### Architecture

```text
User Touch → GestureDetector → WorkspaceCubit → CustomPainter → Canvas
```

### Key Rules

| Rule           | Detail                                           |
| -------------- | ------------------------------------------------ |
| Input          | Sentuhan jari via `GestureDetector`              |
| Stroke storage | List of stroke objects dalam Cubit state         |
| Color change   | Hanya berlaku untuk stroke **berikutnya**        |
| Placeholder    | Visible saat `strokes.isEmpty`                   |
| Clear          | Hapus seluruh strokes dalam satu langkah         |
| Undo/Redo      | Out of scope v1                                  |
| Rebuild safe   | Widget rebuild **tidak boleh** menghapus strokes |

---

## Export Pipeline Pattern

Pipeline untuk mengekspor canvas ke file gambar.

### Flow

```text
Canvas Strokes
    → CustomPainter render ke Picture
    → Picture.toImage() (resolusi = canvas size × devicePixelRatio)
    → Format branch:
        JPG → Tambah latar putih solid → encode JPG
        PNG → Pertahankan transparansi → encode PNG
    → FileName normalization (trim, sanitize, collision suffix)
    → MediaStorageGateway.save()
    → Result (success path / failure reason)
```

### Filename Rules

| Rule        | Implementasi                                |
| ----------- | ------------------------------------------- |
| Trim        | Hilangkan whitespace kiri-kanan             |
| Sanitize    | Karakter terlarang → `_`                    |
| Empty check | Gagal jika nama kosong setelah sanitization |
| Collision   | Tambah suffix `_yyyyMMdd_HHmmss`            |

---

## Gateway & Adapter Pattern

Semua interaksi dengan platform Android melalui abstraksi gateway.

### Gateway Contracts

| Gateway               | Purpose                              | Layer                        |
| --------------------- | ------------------------------------ | ---------------------------- |
| `PermissionGateway`   | Check & request storage permission   | application → infrastructure |
| `MediaStorageGateway` | Simpan file ke koleksi gambar publik | application → infrastructure |
| `TimeProvider`        | Timestamp untuk filename suffix      | application → infrastructure |
| `ImageExporter`       | Canvas capture ke image bytes        | application → infrastructure |

### Adapter Implementations

- Adapter berada di `infrastructure/` layer
- Adapter mengimplement gateway interface dari `application/` atau `domain/`
- Injected ke Cubit/UseCase via constructor injection

---

## Responsive Layout Pattern

### Strategy

Layout responsive menggunakan pendekatan **Flutter native**, bukan ScreenUtil.

| Tool                    | Penggunaan                                          |
| ----------------------- | --------------------------------------------------- |
| `LayoutBuilder`         | Mendapatkan constraint parent untuk adaptive layout |
| `MediaQuery.sizeOf`     | Mengetahui ukuran layar untuk breakpoint            |
| `Expanded` / `Flexible` | Distribusi ruang dalam Row/Column                   |
| `ConstrainedBox`        | Membatasi max width konten pada tablet              |
| `SafeArea`              | Handling system insets dan edge-to-edge             |

### ScreenUtil — Hanya Helper Token

```dart
// ✅ BOLEH — ScreenUtil untuk design token
fontSize: 14.sp,
padding: EdgeInsets.all(16.w),
borderRadius: BorderRadius.circular(12.r),

// ❌ DILARANG — ScreenUtil untuk layout structure
width: 0.8.sw,  // Jangan gunakan untuk sizing utama
height: 200.h,  // Jangan gunakan untuk fixed height layout
```

### Device Category

| Category        | Width Range | Contoh             |
| --------------- | ----------- | ------------------ |
| Phone (compact) | < 600dp     | Smartphone standar |
| Tablet (medium) | ≥ 600dp     | Tablet portrait    |

Tablet menggunakan **centered constrained layout** (bukan dual-pane).

---

## Navigation Pattern

Named routes bawaan Flutter — tanpa `go_router`.

```dart
// Route didaftarkan di MaterialApp.routes pada main.dart
MaterialApp(
  routes: {
    RouteNames.splash: (_) => const SplashPage(),
    RouteNames.mainMenu: (_) => const MainMenuPage(),
    RouteNames.workspace: (_) => const SignatureWorkspacePage(),
  },
);

// Navigasi via named routes
Navigator.pushNamed(context, RouteNames.workspace);
```

### Flow Inti

```text
Launcher → SplashPage → MainMenuPage → SignatureWorkspacePage
                              ↕                    ↕
                         HelpSheet            ColorPickerSheet
                         AboutSheet           SaveSignatureSheet
```

---

## Dependency Injection Pattern

Constructor injection manual — tanpa service locator (`get_it`/`injectable`).

### Pattern

```dart
// Di widget tree, gunakan BlocProvider / RepositoryProvider
BlocProvider(
  create: (context) => WorkspaceCubit(
    saveUseCase: SaveSignatureUseCase(
      mediaStorage: context.read<MediaStorageGateway>(),
      permission: context.read<PermissionGateway>(),
    ),
  ),
  child: const SignatureWorkspacePage(),
);
```

### Rules

- Cubit menerima dependencies via **constructor**
- `BlocProvider` / `RepositoryProvider` sebagai DI container di widget tree
- Tidak ada singleton global atau service locator
- Infrastructure implementations di-inject ke application layer

## Related Documents

- [Specification Overview](SPECIFICATION_OVERVIEW.md) — Overview semua spec
- [Testing Guide](TESTING_GUIDE.md) — Testing per layer
- [UI/UX Guide](UI_UX_GUIDE.md) — Material 3 dan responsive guidelines
