# Development Workflow Guide — Tanda Tangan Digital Flutter

Panduan ini mencakup development workflows, commit standards, testing procedures,
code quality, dan session management untuk project TTDigital Flutter.

**Last Updated**: March 29, 2026

## Git Workflow

### Commit Message Format

Gunakan conventional commit format:

```text
type(scope): description

Examples:
feat(canvas): implement CustomPainter stroke rendering
feat(export): add JPG export with white background
fix(save): resolve filename collision suffix format
fix(ui): fix overflow on tablet portrait layout
perf(canvas): optimize stroke rendering performance
refactor(cubit): simplify WorkspaceCubit state mapping
test(domain): add FileName value object unit tests
style(theme): update Material 3 color scheme tokens
docs(readme): update project setup instructions
chore(deps): update flutter_bloc to latest version
```

### Commit Types

| Type       | Penggunaan                                   |
| ---------- | -------------------------------------------- |
| `feat`     | Fitur baru                                   |
| `fix`      | Bug fixes                                    |
| `perf`     | Performance improvements                     |
| `refactor` | Restructuring tanpa perubahan fungsionalitas |
| `test`     | Menambah atau update tests                   |
| `style`    | Code formatting dan style                    |
| `docs`     | Update dokumentasi                           |
| `chore`    | Maintenance dan dependency updates           |

### Branch Naming Convention

```text
feature/feature-name
bugfix/issue-description
hotfix/critical-fix
refactor/code-improvement

Examples:
feature/project-foundation
feature/signature-canvas
feature/save-dialog-export
bugfix/permission-denied-handling
hotfix/canvas-stroke-loss
refactor/export-pipeline
```

## Testing Workflow

### Basic Testing Commands

```bash
# Run all tests with detailed output (required format)
flutter test --reporter=expanded

# Run specific test file
flutter test test/path/to/test_file.dart --reporter=expanded

# Static analysis
dart analyze

# Format code
dart format .

# Generate coverage report
flutter test --coverage
```

### Test Organization

```text
test/
├── src/
│   ├── features/
│   │   ├── signature_workspace/
│   │   │   ├── domain/          # Value object & business rule tests
│   │   │   ├── application/     # Use case tests
│   │   │   ├── presentation/    # Cubit & widget tests
│   │   │   └── infrastructure/  # Adapter tests
│   │   ├── splash/
│   │   ├── main_menu/
│   │   ├── help/
│   │   └── about/
│   └── app/
│       ├── theme/               # Theme tests
│       └── responsive/          # Responsive breakpoint tests
└── widget_test.dart
```

### Test Naming Convention

```dart
// Format: should_[expected behavior]_when_[condition]
void main() {
  group('FileName', () {
    test('should trim whitespace when created', () {
      // Test implementation
    });

    test('should replace forbidden characters with underscore', () {
      // Test implementation
    });

    test('should fail validation when name is empty after sanitization', () {
      // Test implementation
    });
  });
}
```

## Code Quality Workflow

### Pre-Commit Checklist

```bash
# 1. Format code
dart format .

# 2. Analyze for issues
dart analyze

# 3. Run all tests
flutter test --reporter=expanded

# 4. Build check (optional)
flutter build apk --debug
```

### Code Review Checklist

Sebelum submit PR, pastikan:

- [ ] Semua tests pass dengan `--reporter=expanded`
- [ ] Code diformat (`dart format .`)
- [ ] Tidak ada analyzer warnings (`dart analyze`)
- [ ] Error handling diimplementasi dengan benar
- [ ] Warna via `Theme.of(context)` — tidak ada hardcoded hex
- [ ] `const` constructors digunakan di mana mungkin
- [ ] Domain layer tidak import `package:flutter/`
- [ ] ScreenUtil hanya untuk font/spacing/radius tokens
- [ ] Layout responsive via `LayoutBuilder`/`MediaQuery`
- [ ] `SafeArea` digunakan pada surface dengan aksi penting
- [ ] Session memory di-update jika ada keputusan teknis penting

## Session Memory Management

Setiap kali **satu fitur atau fase SDLC selesai**, simpan rekap ke
`.github/instructions/memory.instructions.md`. Ini penting karena setiap fase
development dimulai di sesi chat baru.

### Yang Harus Dicatat

- Keputusan teknis penting (library, pattern, atau pendekatan yang dipilih)
- Perubahan arsitektur atau konvensi baru
- Hal-hal yang perlu diingat untuk fase berikutnya
- Status implementasi fitur (selesai, partial, atau blocked)

### Format Penulisan

```markdown
## [Nama Fitur / Fase]

- **Status**: Selesai / In Progress / Blocked
- **Keputusan**: [ringkasan keputusan teknis]
- **Catatan untuk sesi berikutnya**: [hal yang perlu diperhatikan]
```

### Kapan Harus Update

- Setelah menyelesaikan satu plan (misal: Plan 1 Foundation selesai)
- Ketika ada keputusan teknis signifikan
- Ketika menemukan issue yang mempengaruhi plan selanjutnya

## Development Environment Setup

### Required Tools

```bash
# Check Flutter installation
flutter doctor

# Get project dependencies
flutter pub get

# Clean build artifacts
flutter clean

# Run on Android emulator
flutter run

# Run on physical device
flutter run -d <device-id>
```

### IDE Configuration (VS Code)

Recommended Extensions:

- Flutter
- Dart
- Flutter Tree
- Flutter Widget Snippets
- GitLens
- Error Lens

### Key Dependencies

```yaml
dependencies:
  flutter_bloc: ^8.x.x      # State management (Cubit)
  flutter_screenutil: ^5.x.x # Font/spacing helper only
  google_fonts: ^6.x.x       # Manrope + Inter typography
  equatable: ^2.x.x          # Value object equality
  permission_handler: ^11.x.x # Android permissions
  path_provider: ^2.x.x      # File paths

dev_dependencies:
  bloc_test: ^9.x.x          # Cubit testing
  mocktail: ^1.x.x           # Mocking
```

## SDLC Enforcement

### Sequential Plan Execution

Plans **harus** dieksekusi secara berurutan. Tidak boleh skip:

```text
Plan 1 → Plan 2 → Plan 3 → ... → Plan 13
```

### Task Tracking

Setelah setiap task selesai, update kolom `Completed` dan `Date` pada tabel
task di file plan yang bersangkutan.

### Phase Verification

Setelah setiap phase selesai:

1. Jalankan `dart analyze`
2. Jalankan `flutter test --reporter=expanded`
3. Verifikasi output sesuai acceptance criteria plan

## Related Documents

- [Execution Workflow](EXECUTION_WORKFLOW.md) — Phased execution strategy
- [Testing Guide](TESTING_GUIDE.md) — Comprehensive testing strategies
- [Architecture Patterns](ARCHITECTURE_PATTERNS.md) — Code patterns
