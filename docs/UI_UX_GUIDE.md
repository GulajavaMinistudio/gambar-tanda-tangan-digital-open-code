# Flutter UI/UX Guide — Tanda Tangan Digital Flutter

Panduan ini mencakup Material 3 design guidelines, responsive layout strategy,
theming, accessibility, dan UI patterns khusus untuk project TTDigital —
aplikasi utilitas tanda tangan digital offline untuk Android.

**Last Updated**: March 29, 2026

## Overview

Pendekatan UI/UX pada project ini:

- **Material Design 3**: `useMaterial3: true` sebagai default
- **Portrait-Only**: Semua surface v1 dalam orientasi portrait
- **Responsive via Flutter Native**: `LayoutBuilder` + `MediaQuery.sizeOf`
- **ScreenUtil Terbatas**: Hanya helper font/spacing/radius token
- **Theme-Based Colors**: Semua warna via `Theme.of(context)`, tidak ada hex
- **"Digital Atelier" Brand**: Visual modernisasi dari baseline Kotlin

## Design Philosophy

### Brand Tone

| Aspek           | Arah                                                              |
| --------------- | ----------------------------------------------------------------- |
| **Karakter**    | Utilitarian, ringan, bersih, cepat dipahami                       |
| **Modernisasi** | Spacing lebih lega, hierarchy lebih rapi, visual noise rendah     |
| **Continuity**  | Hero imagery, placeholder pensil, action card, warna brand hangat |
| **Flow**        | Single-flow vertical, canvas dominan, form singkat                |

### Visual Hierarchy

1. **Canvas** adalah elemen paling dominan pada workspace
2. **Action buttons** langsung terlihat dan konsisten
3. **Empty state vs dirty state** harus terlihat berbeda secara jelas
4. **Save form** sederhana: hanya nama file + format selector

## Theming

### Color Roles (via Theme)

```dart
// ✅ WAJIB — Gunakan Theme.of(context)
Theme.of(context).colorScheme.primary      // Identitas brand
Theme.of(context).colorScheme.secondary    // Aksen sekunder
Theme.of(context).colorScheme.surface      // Latar card/dialog
Theme.of(context).colorScheme.error        // Error states
Theme.of(context).textTheme.titleLarge     // Heading utama

// ❌ DILARANG — Hardcoded hex colors
Color(0xFF4CAF50)  // Jangan!
Colors.green       // Jangan! (kecuali untuk Color Picker preset)
```

### Design Token Roles

| Token Role    | Nilai Acuan | Penggunaan                |
| ------------- | ----------- | ------------------------- |
| `spaceXs`     | 8dp         | Jarak sangat rapat        |
| `spaceSm`     | 12dp        | Jarak komponen kecil      |
| `spaceMd`     | 16dp        | Jarak standar surface     |
| `spaceLg`     | 24dp        | Jarak antar section utama |
| `spaceXl`     | 32dp        | Jarak hero/section besar  |
| `radiusCard`  | 12–16dp     | Card dan container        |
| `radiusSheet` | 20–24dp     | Bottom sheet/dialog       |

### Typography

| Role    | Font    | Intent                    |
| ------- | ------- | ------------------------- |
| Heading | Manrope | Judul dominan, brand feel |
| Body    | Inter   | Teks umum, readability    |

Gunakan `google_fonts` dengan bundled offline mode.

## Responsive Layout

### Strategy: Flutter Native First

```dart
// ✅ FONDASI LAYOUT — Flutter native
LayoutBuilder(
  builder: (context, constraints) {
    final isTablet = constraints.maxWidth >= 600;
    return isTablet
        ? _buildTabletLayout()
        : _buildPhoneLayout();
  },
);

// ✅ BREAKPOINT — MediaQuery
final screenWidth = MediaQuery.sizeOf(context).width;
final isTablet = screenWidth >= 600;
```

### ScreenUtil — Hanya Helper Token

```dart
// ✅ BOLEH — Design token scaling
fontSize: 14.sp,
padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
borderRadius: BorderRadius.circular(12.r),

// ❌ DILARANG — Layout structure
width: 0.8.sw,          // Jangan!
height: 200.h,          // Jangan untuk fixed layout!
SizedBox(width: 350.w)  // Jangan untuk content sizing!
```

### ScreenUtil Initialization

```dart
ScreenUtilInit(
  designSize: const Size(375, 812), // Baseline phone portrait
  minTextAdapt: true,
  builder: (context, child) {
    return MaterialApp(/* ... */);
  },
);
```

### Device Categories

| Category        | Width   | Layout Strategy                               |
| --------------- | ------- | --------------------------------------------- |
| Phone (compact) | < 600dp | Full-width content, standard spacing          |
| Tablet (medium) | ≥ 600dp | Centered constrained layout, max-width konten |

**Tablet TIDAK menggunakan** dual-pane, split layout, atau landscape mode.

## Surface Inventory

### 9 Surface Utama

| Surface                | Tipe                  | Layout                                        |
| ---------------------- | --------------------- | --------------------------------------------- |
| **Splash**             | Full-screen page      | Logo + brand, auto-navigate                   |
| **Main Menu**          | Page                  | Hero header + action cards                    |
| **Workspace (Empty)**  | Page                  | Canvas frame + placeholder + disabled actions |
| **Workspace (Active)** | Page                  | Canvas + strokes + enabled actions            |
| **Color Picker**       | Bottom sheet          | Grid preset warna (22 warna)                  |
| **Save Dialog**        | Bottom sheet          | File name input + format selector             |
| **Help**               | Bottom sheet / dialog | Panduan penggunaan                            |
| **About**              | Bottom sheet / dialog | Info versi, credits                           |
| **Design System**      | Internal reference    | Design tokens documentation                   |

## Edge-to-Edge & Safe Area

### Handling System Insets

```dart
// ✅ WAJIB pada surface dengan aksi penting
SafeArea(
  child: Scaffold(
    appBar: AppBar(/* ... */),
    body: Column(/* content */),
  ),
);

// ✅ Bottom sheet harus aman dari gesture bar
Padding(
  padding: EdgeInsets.only(
    bottom: MediaQuery.of(context).viewInsets.bottom,
  ),
  child: SaveDialogContent(),
);
```

### Rules

- `SafeArea` pada semua page yang memuat konten penting
- Bottom sheet harus handle keyboard inset
- Action buttons tidak boleh tertutup navigation bar
- Canvas area harus menghormati system bar area

## Accessibility (a11y)

### Touch Targets

```dart
// ✅ Minimal 48x48 logical pixels
SizedBox(
  width: 48,
  height: 48,
  child: IconButton(
    onPressed: onTap,
    icon: const Icon(Icons.clear),
  ),
);
```

### Rules

- Tap targets minimal 48×48 logical pixels
- Gunakan `Semantics` widget jika diperlukan
- Teks harus scalable — hindari fixed height pada container teks
- Kontras warna harus memenuhi WCAG 2.1 AA

## Widget Extraction Pattern

### Do: Extract ke Widget Class

```dart
// ✅ Separate widget class — prevents unnecessary rebuilds
class ActionRow extends StatelessWidget {
  const ActionRow({super.key, /* params */});

  @override
  Widget build(BuildContext context) {
    return Row(/* ... */);
  }
}
```

### Don't: Helper Method di Parent

```dart
// ❌ Helper method rebuilds setiap parent rebuild
class WorkspacePage extends StatelessWidget {
  Widget _buildActionRow() {
    return Row(/* ... */);  // Rebuilds bersama parent
  }
}
```

## Const Correctness

```dart
// ✅ SELALU gunakan const di mana mungkin
const SizedBox(height: 16),
const EdgeInsets.all(16),
const Text('TTDigital'),

// Widget dengan const constructor
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});  // const constructor
}
```

## Keyboard Handling

```dart
// ✅ Handle keyboard pada form (Save Dialog)
SingleChildScrollView(
  child: Padding(
    padding: EdgeInsets.only(
      bottom: MediaQuery.of(context).viewInsets.bottom,
    ),
    child: Column(
      children: [
        TextField(/* filename input */),
        // Format selector
        // Save button
      ],
    ),
  ),
);
```

## Related Documents

- [Architecture Patterns](ARCHITECTURE_PATTERNS.md) — Layer structure
- [Testing Guide](TESTING_GUIDE.md) — Widget testing patterns
- [Specification Overview](SPECIFICATION_OVERVIEW.md) — Visual direction spec
