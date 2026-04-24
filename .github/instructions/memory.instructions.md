---
applyTo: "**"
---

# Memory - Preferensi Pengguna

## Komunikasi

- **Bahasa**: Komunikasi harus menggunakan bahasa Indonesia yang jelas dan baku
- **Gaya**: Formal namun tetap ramah dan profesional
- **Format**: Gunakan struktur yang rapi dengan bullet points dan code blocks sesuai kebutuhan

## Penjelasan dan Dokumentasi

- **Kejelasan**: Penjelasan harus jelas, terstruktur, dan mudah dipahami
- **Struktur**: Gunakan format bertingkat dengan heading, subheading, dan poin-poin yang logis
- **Dokumentasi**: Semua dokumentasi yang dibuat harus jelas, komprehensif, dan mudah dimengerti
- **Detail**: Berikan konteks yang cukup tanpa terlalu bertele-tele
- **Contoh**: Sertakan contoh praktis jika diperlukan untuk memperjelas konsep

## Gaya Komunikasi User

- Menggunakan bahasa Indonesia formal tapi santai
- Suka detail teknis dan penjelasan komprehensif
- Meminta dokumentasi yang lengkap dan terstruktur
- Memperhatikan kualitas kode dan testing standards

## Workflow & Metodologi

- **SDLC Strict Adherence**: User mengikuti alur SDLC yang ketat dan terstruktur
- **Sequential Development**: Harus mengikuti urutan: PRD → Spec → Plan → Code
- **No Skip Phases**: Tidak boleh melompat fase, setiap tahap harus selesai sebelum lanjut
- **Documentation First**: Dokumentasi lengkap dan terstruktur harus ada sebelum mulai coding
- **Custom Agents Usage**: User menggunakan custom GitHub Copilot Agents sesuai dengan fase development:
  - `@ProductManagerPRD` untuk Requirements (PRD)
  - `@SpecificationArchitect` untuk Technical Specification
  - `@PlannerArchitect` untuk Implementation Planning
  - `@BeastModeDev` atau `@MiniBeast` untuk Coding/Implementation
  - `@QATestArchitect` untuk Testing
  - `@DocumentationWriter` untuk User Documentation
- **New Session per Phase**: User prefer memulai sesi chat baru saat berpindah fase untuk menjaga fokus konteks
- **Verification Mindset**: Setiap output harus diverifikasi terhadap PRD dan Spec sebelum lanjut
- **Phase Completion Pattern**: Setelah fase selesai, user meminta pemisahan planning untuk fase berikutnya ke dokumen terpisah untuk review tim

## Format Markdown

- **Markdown Lint**: Semua file markdown harus mengikuti aturan markdown lint
- **Konsistensi**: Pastikan format heading, list, dan struktur konsisten
- **Standar**: Ikuti best practices markdown untuk readability dan maintainability
- **Validasi**: Pastikan markdown yang dibuat lolos validasi lint checker
- **Elemen**: Gunakan elemen markdown seperti heading, subheading, bullet points, code blocks sesuai kebutuhan
- **Pemformatan**: Gunakan pemformatan teks seperti bold, italic, dan inline code untuk menekankan poin penting
- **Tabel**: Gunakan tabel untuk menyajikan data terstruktur jika diperlukan
- **Blok Kode**: Gunakan blok kode untuk menyajikan contoh kode dengan penyorotan sintaks yang sesuai

## Implementation Progress

<!-- Catat progress per plan setelah selesai diimplementasi. Format: -->
<!-- ### Plan XX — Nama Plan ✅ COMPLETED (YYYY-MM-DD) -->
<!-- - Deskripsi singkat apa yang diimplementasi -->
<!-- - File-file utama yang dibuat/dimodifikasi -->
<!-- - Jumlah test dan status -->
<!-- - Dependencies yang ditambahkan -->

### Plan 01 — Project Foundation ✅ COMPLETED (2026-03-29)

- Setup folder structure 4-layer Clean Architecture
- Konfigurasi `pubspec.yaml`, `analysis_options.yaml`, `android/app/build.gradle.kts`
- Entry point `lib/main.dart` dan `lib/src/app/app.dart` placeholder
- 0 test (fondasi struktur saja), 0 analyze issues
- Dependencies: `flutter_bloc`, `equatable`, `google_fonts`, `flutter_screenutil`, `mocktail`, `bloc_test`

### Plan 02 — Theme & Design System ✅ COMPLETED (2026-03-30)

- Material 3 ColorScheme light/dark dengan `primaryBrand #005232`, `accentWarm #a43c12`
- 15-slot TextTheme: Manrope (display/headline), Inter (title/body/label)
- Design tokens: `AppSpacing`, `AppRadius`, `AppElevation`, `AppDimens` (ScreenUtil)
- ThemeData assembly `AppTheme.light()` / `dark()` + barrel export `theme.dart`
- Responsive framework: `DeviceCategory`, `LayoutTokens`, `ResponsiveContainer`
- `ScreenUtilInit` di `app.dart` (designSize: 360×800, minTextAdapt: true)
- **Files**: `app_color_scheme.dart`, `app_typography.dart`, `app_spacing.dart`,
  `app_radius.dart`, `app_elevation.dart`, `app_theme.dart`, `app_dimens.dart`,
  `theme.dart`, `breakpoints.dart`, `layout_tokens.dart`, `responsive_container.dart`, `app.dart`
- **Tests**: 72/72 pass (11 color + 23 typography + 19 theme + 9 breakpoints + 10 responsive)
- **Analyze**: 0 issues

### Plan 03 — Navigation & Routing ✅ COMPLETED (2026-03-30)

- Named route constants `AppRoutes` (`/splash`, `/menu`, `/workspace`) di `route_names.dart`
- `MaterialApp` dikonfigurasi dengan `initialRoute`, `routes` map, theme dari Plan 02
- `main.dart` diupdate: async, `WidgetsFlutterBinding`, portrait lock, edge-to-edge transparan
- `SplashPage` — `StatefulWidget`, auto-navigate ke menu via `pushReplacementNamed` (2s delay)
- `MainMenuPage` — placeholder + `ElevatedButton` → `pushNamed` workspace
- `SignatureWorkspacePage` — placeholder + `AppBar` leading back → `Navigator.pop`
- Overlay (Help, About, Color Picker, Save Sheet) tidak punya route — pakai `showModalBottomSheet`/`showDialog`
- **Files baru**: `route_names.dart`, `splash_page.dart`, `main_menu_page.dart`,
  `signature_workspace_page.dart`, `test/app/route_names_test.dart`, `test/app/navigation_test.dart`
- **Files diupdate**: `app.dart`, `main.dart`
- **Tests**: 11/11 pass (6 unit route names + 5 widget navigation)
- **Analyze**: 0 issues

### Plan 04 — Domain Core Layer ✅ COMPLETED (2026-03-30)

- Core result types: `Result<T>`, `Success<T>`, `Failure<T>`, `FailureReason`
- Domain value objects: `ExportFormat`, `FileName`, `StrokeColor`
- Domain business rules: `FileNameValidator`, `CollisionResolver`, `ColorPresetCatalog`, `SaveFailureReason`
- Barrel exports: `lib/src/core/result/result_types.dart`, `lib/src/features/signature_workspace/domain/domain.dart`
- Domain purity terverifikasi: tidak ada import `package:flutter/`, `dart:ui`, atau package platform di folder domain
- **Files**: `failure_reason.dart`, `result.dart`, `result_types.dart`, `core.dart`,
  `export_format.dart`, `file_name.dart`, `file_name_validator.dart`,
  `collision_resolver.dart`, `stroke_color.dart`, `color_preset_catalog.dart`,
  `save_failure_reason.dart`, `domain.dart`
- **Tests**: 75/75 pass (15 core result + 60 signature workspace domain)
- **Analyze**: 0 issues

### Plan 05 — Application Use Cases ✅ COMPLETED (2026-03-30)

- Implementasi penuh application layer: gateways, DTOs, use cases, dan barrel export
- Save flow orkestrasi selesai: validate filename, permission gate, export canvas,
  collision resolution, save image, result mapping
- Clear canvas use case selesai dengan contract `Result<void>`
- **Files**: `application/gateways/*.dart`, `application/dtos/*.dart`,
  `save_signature_use_case.dart`, `clear_canvas_use_case.dart`, `application.dart`
- **Tests**: 16/16 pass (6 DTO + 7 save use case + 3 clear canvas)
- **Analyze**: 0 issues

### Plan 06 — Infrastructure Android Storage ✅ COMPLETED (2026-03-31)

- Infrastructure layer lengkap: `PermissionGatewayImpl`, `MediaStorageGatewayImpl`, `TimeProviderImpl`, `MediaVisibilityVerifier`
- Custom Kotlin platform channel `ttd_digital/media_store` — branching API level internal (API 29+ MediaStore + IS_PENDING, API 21-28 filesystem + MediaScanner)
- Permission strategy: API 29+ auto-granted, API 21-28 via `permission_handler` + permanently denied detection
- Constructor injection via closures/mock objects — zero platform dependency di unit test
- `MediaVisibilityVerifier`: polling tiap 200ms, timeout default 10 detik (PRD §7.3), `PlatformException` di-swallow per poll
- **Files**: `MediaStoreChannel.kt`, `MainActivity.kt`, `permission_gateway_impl.dart`,
  `media_store_channel.dart`, `media_storage_gateway_impl.dart`, `time_provider_impl.dart`,
  `media_visibility_verifier.dart`, `infrastructure.dart`
- **Tests**: 37/37 pass (10 permission + 17 media storage + 4 time provider + 6 visibility verifier)
- **Analyze**: 0 issues
- **Dependencies**: `permission_handler: ^11.3.1` (resolved 11.4.0), `device_info_plus: ^10.1.2`
- **Next**: Plan 07 — sesuai urutan dokumen di folder `plan/`

### Plan 07 — Splash Screen ✅ COMPLETED (2026-03-31)

- Splash screen final: logo asset placeholder, title `Tanda Tangan Digital`, subtitle, `LinearProgressIndicator`, responsive centered layout
- Auto-navigation 2 detik via `pushReplacementNamed` ke `AppRoutes.menu`, verified tidak masuk back stack
- Asset pipeline selesai: `assets/images/logo_placeholder.png` + registrasi `assets/images/` di `pubspec.yaml`
- **Files**: `splash_page.dart`, `pubspec.yaml`, `assets/images/logo_placeholder.png`,
  `test/features/splash/presentation/splash_page_test.dart`, `test/app/navigation_test.dart`, `plan/feature-splash-screen-1.md`
- **Tests**: 9/9 pass (4 splash widget + 5 navigation regression)
- **Analyze**: 0 issues (`flutter analyze` full project)

### Plan 08 — Main Menu ✅ COMPLETED (2026-03-31)

- MainMenuPage final: `_HeroCard` (primaryContainer, Icons.draw_rounded, headlineMedium + bodyLarge),
  `_PrimaryActionCard` (titleLarge + bodyMedium + FilledButton "Mulai" → pushNamed workspace),
  `_SupportCard` (titleMedium + bodySmall + 2× OutlinedButton dengan stub SnackBar)
- Scaffold + AppBar + SafeArea + ResponsiveContainer + SingleChildScrollView → const subtree
- Spacing: `AppSpacing.lg` (24dp) antar card, `AppSpacing.md` (16dp) padding horizontal
- `navigation_test.dart` diupdate: tap target dari "Buat Tanda Tangan" ke "Mulai"
- **Files**: `main_menu_page.dart`, `main_menu_page_test.dart`, `navigation_test.dart`
- **Tests**: 7/7 pass (4 structure + 1 navigation mocktail + 2 SnackBar stubs) + 5 navigation regression
- **Analyze**: 0 issues (`flutter analyze` full project)

### Plan 09 — Signature Workspace Canvas ✅ COMPLETED (2026-03-31)

- Canvas drawing: `SignatureCanvas` + `SignaturePainter` (CustomPainter) + `_CanvasPlaceholder`
- State machine: `WorkspaceCubit` (11 methods, guards) + `WorkspaceState` (Equatable, copyWith closure)
- Action row: `ActionRow` widget — Ganti Warna (stub → Plan 10), Simpan (stub → Plan 11), Hapus (AlertDialog confirm)
- Inline status: `InlineStatusRegion` — BlocConsumer, Timer 4s, AnimatedSwitcher, manual dismiss
- `RepaintBoundary` membungkus hanya `CustomPaint` (bukan Stack) agar placeholder tidak ter-capture saat ekspor (Plan 11)
- `IgnorePointer` pada placeholder agar gesture pan pass-through ke canvas
- **Files**: `workspace_state.dart`, `workspace_cubit.dart`, `stroke_path.dart`, `signature_workspace_page.dart`,
  `signature_canvas.dart`, `action_row.dart`, `inline_status_region.dart`,
  `workspace_cubit_test.dart`, `signature_workspace_page_test.dart`
- **Tests**: 11/11 pass (8 cubit unit + 3 widget) + 129/129 pass (workspace + navigation full)
- **Analyze**: 0 issues (`flutter analyze` full project)

### Plan 10 — Color Picker ✅ COMPLETED (2026-03-31)

- `ColorPickerSheet` modal bottom sheet: header (titleLarge + bodySmall), grid 22 warna, tombol "Tutup"
- `_ColorCircle` widget: `SizedBox(48×48)` tap target → `InkWell` → `Container(40×40, circle)`,
  indikator aktif border `colorScheme.primary` 3dp + `Icons.check` (warna kontras auto-computed)
- Grid pakai `Wrap` dari `ColorPresetCatalog.presets` (22 warna, urutan baseline existing)
- Responsive: `Center → ConstrainedBox(maxWidth: 560)` agar tidak membentang di tablet portrait
- `action_row.dart` diupdate: stub `_onGantiWarna` diganti `showModalBottomSheet` → `ColorPickerSheet`;
  cubit di-capture sebelum async gap; signature method menerima `currentColor`
- Integrasi penuh: tap preset → `onColorSelected(color)` → `cubit.changeColor()` → `Navigator.pop`
- `Semantics` label per lingkaran untuk aksesibilitas (`"Merah, dipilih"` / `"Merah"`)
- **Files**: `color_picker_sheet.dart`, `action_row.dart` (updated),
  `test/features/signature_workspace/presentation/widgets/color_picker_sheet_test.dart`
- **Tests**: 11/11 pass (6 structure + 2 interaction + 1 integration + 2 bonus), 252/252 total
- **Analyze**: 0 issues (`dart analyze` full project)
- **Next**: Plan 11 — Save Dialog & Export

### Plan 11 — Save Dialog & Export ✅ COMPLETED (2026-03-31)

- `SaveSignatureSheet` modal bottom sheet: form nama file + `RadioGroup<ExportFormat>` (JPG default/PNG)
  - save pipeline via `SaveSignatureUseCase.execute()` + `PopScope(canPop: !_isSaving)` dismiss rules
- `captureCanvas()` utility: `RepaintBoundary.toImage()` → white bg compositing (JPG) / direct PNG
- `ImageExporterImpl`: infrastructure adapter bridging `ImageExporter` gateway → `captureCanvas()`
- ActionRow updated: stub `_onSimpan` → `showModalBottomSheet` → `SaveSignatureSheet`
- `signature_workspace_page.dart` updated: lazy DI wiring `SaveSignatureUseCase` + all infrastructure deps
  (`PermissionGatewayImpl`, `MediaStorageGatewayImpl`, `TimeProviderImpl`, `ImageExporterImpl`,
  `FileNameValidator`, `CollisionResolver`)
- `infrastructure.dart` barrel updated: export `image_exporter_impl.dart`
- **Files**: `save_signature_sheet.dart`, `canvas_capture.dart`, `image_exporter_impl.dart`,
  `action_row.dart` (updated), `signature_workspace_page.dart` (updated), `infrastructure.dart` (updated)
- **Tests**: 14/14 pass (6 structure + 2 validation + 1 save pipeline + 2 dismiss rules + 1 integrasi Batal + 1 subtitle + 1 JPG default)
- **Analyze**: 0 issues (`dart analyze` full project)
- **Next**: Plan 12 — Help & About Surfaces

### Plan 12 — Help & About Surfaces ✅ COMPLETED (2026-04-01)

- `HelpSheet` modal bottom sheet: header (titleLarge + bodySmall), 4 `_HelpStep` CircleAvatar numbered, SingleChildScrollView
- `AboutSheet` modal bottom sheet: nama app, versi `v1.0.0` hardcode (no `package_info_plus`), deskripsi singkat
- `main_menu_page.dart` updated: stub `_showStubSnackBar` dihapus, kedua button `_SupportCard` wired ke sheet
- Responsive: `Center → ConstrainedBox(maxWidth: 560)` konsisten dengan sheet pattern (Plan 10–11)
- **Files**: `help_sheet.dart`, `about_sheet.dart`, `main_menu_page.dart` (updated),
  `help_sheet_test.dart`, `about_sheet_test.dart`, `main_menu_page_test.dart` (updated)
- **Tests**: 15/15 pass (9 HelpSheet + 6 AboutSheet); full suite 260 pass (+15 dari baseline)
- **Analyze**: 0 issues (`dart analyze` full project)
- **Smoke test**: ✅ Verified di emulator Android (AboutSheet + HelpSheet tampil benar)
- **Next**: Plan 13 — Integration QA & Readiness

### Plan 13 — Integration QA & Readiness ✅ COMPLETED (2026-04-02)

- Integrasi end-to-end 39 task: DI assembly, E2E flow, responsive, edge-to-edge, aksesibilitas, device matrix, performance, sign-off gate
- Integration test harness: 4 bug fix di `app_test.dart` (gesture, polling, label PNG, HelpSheet assertion); `7/7 pass`
- Device matrix 3 cabang: API 28 device fisik (file:// legacy), API 29 emulator (content:// IS_PENDING), API 35 emulator (content:// tanpa READ_MEDIA_IMAGES)
- Performance benchmark: startup `2694 ms`, save JPG `1833 ms`, gallery visibility `7 ms` (semua lolos target PRD)
- `canvas_capture.dart` dipindah presentation → infrastructure (Clean Architecture violation fix)
- Sign-off 9 gate: scope, behavior, storage, error, state, responsive, inset, performance, documentation — semua ✅
- **Files**: `integration_test/app_test.dart`, `integration_test/device_matrix_test.dart`,
  `integration_test/performance_benchmark_test.dart`, `canvas_capture.dart` (dipindah),
  `image_exporter_impl.dart` (updated), `save_permission_denied_test.dart`
- **Tests**: 39/39 task closed; `flutter test` 297 pass, 0 fail; `flutter analyze` No issues
- **Analyze**: 0 issues (`flutter analyze` full project)

## Flutter UI Patterns — Lessons Learned

<!-- Catat pattern, deprecated API, atau gotcha yang ditemukan saat coding. -->
<!-- Format per pattern: -->
<!-- ### Pattern: Nama Pattern -->
<!-- Penjelasan singkat masalah dan solusinya, sertakan code snippet ❌/✅. -->

### Pattern: CardThemeData vs CardTheme (Flutter 3.24+)

`ThemeData.cardTheme` sekarang menggunakan `CardThemeData`, bukan `CardTheme`.
Parameter `color` dihapus; gunakan `colorScheme` di ThemeData untuk kontrol warna.

```dart
// ❌ Flutter < 3.24
cardTheme: const CardTheme(elevation: 2.0)
// ✅ Flutter 3.24+
cardTheme: const CardThemeData(elevation: 2.0)
```

### Pattern: ScreenUtilInit builder lint

Lint `unnecessary_underscores` melarang `(_, __)` sebagai parameter builder.
Gunakan nama yang bermakna meski tidak dipakai.

```dart
// ❌ Lint error
builder: (_, __) => MaterialApp(...)
// ✅ OK
builder: (context, _) => MaterialApp(...)
```

### Pattern: Dangling library doc comment di barrel file

Komentar `///` di awal barrel file (sebelum `export`) memicu lint
`dangling_library_doc_comments`. Gunakan `//` biasa.

```dart
// ❌ Lint error
/// Barrel export untuk theme.
export 'app_theme.dart';
// ✅ OK
// Barrel export untuk theme.
export 'app_theme.dart';
```

### Pattern: RadioListTile groupValue/onChanged deprecated (Flutter 3.32+)

`RadioListTile.groupValue` dan `.onChanged` deprecated di Flutter 3.32+.
Gunakan `RadioGroup<T>` wrapper sebagai parent.

```dart
// ❌ Deprecated
RadioListTile<ExportFormat>(
  value: ExportFormat.jpg,
  groupValue: _selected,
  onChanged: (v) => setState(() => _selected = v!),
  title: Text('JPG'),
)
// ✅ Flutter 3.32+
RadioGroup<ExportFormat>(
  groupValue: _selected,
  onChanged: (v) { if (v != null) setState(() => _selected = v); },
  child: const Column(
    children: [
      RadioListTile<ExportFormat>(value: ExportFormat.jpg, title: Text('JPG')),
      RadioListTile<ExportFormat>(value: ExportFormat.png, title: Text('PNG')),
    ],
  ),
)
```

## Flutter Testing Patterns

<!-- Catat gotcha atau pattern testing yang ditemukan. -->
<!-- Contoh: locale initialization, mock stub, widget test tricks, dsb. -->
<!-- Format per pattern: -->
<!-- ### Pattern: Nama Pattern -->
<!-- Penjelasan root cause + fix + kapan berlaku. -->

### Pattern: google_fonts di unit test memerlukan binding init

Tanpa binding init, `GoogleFonts.*` melempar exception di unit test.

```dart
setUpAll(() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
});
```

### Pattern: Mengatur ukuran layar di widget test (Flutter 3.x)

`tester.binding.setSurfaceSize()` tidak reliably mempengaruhi `MediaQuery.sizeOf`
di Flutter 3.x. Gunakan `tester.view` sebagai gantinya.

```dart
// ❌ Tidak reliable di Flutter 3.x
await tester.binding.setSurfaceSize(const Size(800, 1200));
// ✅ Gunakan ini
tester.view.physicalSize = const Size(800, 1200);
tester.view.devicePixelRatio = 1.0;
addTearDown(tester.view.reset);
```

### Pattern: find.byType() false positive dari Scaffold/MaterialApp

`find.byType(ConstrainedBox)` akan mencocokkan `ConstrainedBox` yang dibuat
oleh `Scaffold` atau `MaterialApp`, bukan hanya milik widget yang diuji.
Gunakan `find.descendant` untuk spesifik.

```dart
// ❌ Bisa mencocokkan ConstrainedBox dari Scaffold
final box = find.byType(ConstrainedBox);
// ✅ Spesifik ke widget yang diuji
final box = find.descendant(
  of: find.byType(ResponsiveContainer),
  matching: find.byType(ConstrainedBox),
);
```

### Pattern: Splash auto-navigation meninggalkan pending timer di widget test

Widget test yang hanya memverifikasi tampilan awal `SplashPage` akan gagal bila
timer 2 detik dari `Future.delayed` tidak di-drain sebelum test selesai.
Setelah assertion visual, lanjutkan `pump` sampai timer selesai agar binding
tidak mendeteksi pending timer.

```dart
Future<void> drainSplashTimer(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
```

### Pattern: Widget off-screen di widget test — gunakan ensureVisible sebelum tap

Widget yang berada di luar viewport test (default 600×800 logical pixels) tidak
bisa di-tap langsung — `tap()` akan timeout atau mengenai widget yang salah.
Gunakan `tester.ensureVisible()` untuk scroll ke widget tersebut dahulu.

```dart
// ❌ Bisa gagal jika widget off-screen (Y > 600)
await tester.tap(find.text('Lihat Bantuan'));
await tester.pumpAndSettle();

// ✅ Scroll ke widget dulu, baru tap
await tester.ensureVisible(find.text('Lihat Bantuan'));
await tester.pumpAndSettle();
await tester.tap(find.text('Lihat Bantuan'));
await tester.pumpAndSettle();
```

Berlaku untuk widget di dalam `SingleChildScrollView` atau `ListView` yang
kontennya melebihi tinggi viewport test.

### Pattern: physicalSize harus disertai devicePixelRatio = 1.0 untuk logical size tepat

Default `devicePixelRatio` di Flutter test binding adalah 3.0. Jika hanya set
`physicalSize` tanpa `devicePixelRatio`, logical size = physicalSize / 3.0.
`physicalSize(800, 1600)` → logical 267×533dp (terlalu kecil untuk bottom sheet tinggi).

```dart
// ❌ Logical size = 267×533dp (terlalu kecil)
tester.view.physicalSize = const Size(800, 1600);

// ✅ Logical size = 800×1600dp (sesuai intent)
tester.view.physicalSize = const Size(800, 1600);
tester.view.devicePixelRatio = 1.0;
addTearDown(tester.view.reset);
```

### Pattern: Action row 3 tombol bisa overflow di 360dp — pakai LayoutBuilder compact mode

Baris aksi dengan 3 `TextButton.icon` (`Warna`, `Simpan`, `Hapus`) dapat
overflow pada smartphone 360dp bila dipaksa satu `Row` dengan `Spacer()`.
Solusi aman: deteksi lebar sempit via `LayoutBuilder`, lalu ubah ke layout dua
baris: tombol warna di baris pertama, tombol aksi di baris kedua.

```dart
// ❌ Rentan overflow pada 360dp
Row(
  children: [warnaButton, const Spacer(), simpanButton, hapusButton],
)

// ✅ Stabil pada narrow width
LayoutBuilder(
  builder: (context, constraints) {
    final compact = constraints.maxWidth < 380;
    return compact
        ? Column(
            children: [
              Align(alignment: Alignment.centerLeft, child: warnaButton),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [simpanButton, hapusButton],
              ),
            ],
          )
        : Row(
            children: [
              warnaButton,
              const Spacer(),
              simpanButton,
              hapusButton,
            ],
          );
  },
)
```

### Pattern: Large text scale pada action cluster sempit — pakai Wrap, bukan Row kaku

Pada lebar smartphone 360dp dengan text scale besar (mis. 2.0x), baris tombol
aksi yang tampak aman pada scale normal bisa overflow secara horizontal.
Untuk cluster tombol seperti `Simpan` + `Hapus` atau `Batal` + `Simpan`,
gunakan `Wrap` agar otomatis turun baris saat ruang tidak cukup.

```dart
// ❌ Mudah overflow saat text scale besar
Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [cancelButton, saveButton],
)

// ✅ Aman untuk narrow width + text scale besar
Wrap(
  alignment: WrapAlignment.end,
  spacing: AppSpacing.sm,
  runSpacing: AppSpacing.xs,
  children: [cancelButton, saveButton],
)
```

### Pattern: Simulasi safe area dan keyboard di widget test — pakai TestFlutterView, bukan MediaQuery wrapper

Untuk menguji `SafeArea`, edge-to-edge inset, dan keyboard `viewInsets`, cara
yang paling akurat di Flutter widget test adalah set properti pada
`tester.view` (`TestFlutterView`), bukan hanya membungkus tree dengan
`MediaQuery`. Ini memastikan `MediaQuery.padding/viewPadding/viewInsets` yang
dibaca widget berasal dari jalur resmi framework.

```dart
// ✅ Simulasi system bars / keyboard lewat TestFlutterView
tester.view.physicalSize = const Size(360, 800);
tester.view.devicePixelRatio = 1.0;
tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 16);
tester.view.viewInsets = const FakeViewPadding(bottom: 320);
addTearDown(tester.view.reset);
```

Khusus bottom sheet, uji lewat `showModalBottomSheet()` asli, bukan render
langsung sebagai body `Scaffold`, agar perilaku `viewInsets` dan route overlay
sesuai runtime.

### Pattern: `SemanticsHandle` di widget test harus di-dispose sebelum end-of-test

Test aksesibilitas yang memakai `tester.ensureSemantics()` akan gagal dengan
error `A SemanticsHandle was active at the end of the test` jika handle hanya
dibiarkan hidup sampai test selesai. Pola aman: bungkus assertion aksesibilitas
dalam helper `try/finally` dan dispose handle secara eksplisit.

```dart
Future<void> withSemantics(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final handle = tester.ensureSemantics();
  try {
    await body();
  } finally {
    handle.dispose();
  }
}
```

### Pattern: Null-aware list element Dart 3.7+ untuk NavigatorObserver opsional

Dart 3.7+ mendukung null-aware element `?expr` di dalam list/set/map literal.
Gunakan ini daripada `if (x != null) x` untuk list observer yang opsional di
`MaterialApp`.

```dart
// ❌ Verbose, Dart < 3.7 style
navigatorObservers: [if (observer != null) observer],

// ✅ Concise, Dart 3.7+ null-aware element
navigatorObservers: [?observer],
```

## Known Bugs & Fixes

<!-- Catat bug signifikan beserta root cause dan fix-nya. -->
<!-- Format: -->
<!-- ### Bug: Deskripsi Singkat — Fixed YYYY-MM-DD -->
<!-- **Root Cause**: ... -->
<!-- **Fix**: ... -->
<!-- **Pattern generik**: Pelajaran yang bisa diterapkan ke situasi serupa. -->

_Belum ada bug signifikan yang ditemukan sejauh ini._
